# Bitwarden desktop, also used as the SSH agent: keys live in the vault and git signs commits with them.
# The agent only answers while Bitwarden is running and unlocked.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  sock = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";

  # Merged into Bitwarden's state file at activation; Bitwarden owns (and writes) everything else
  managedSettings = {
    # Settings > "Enable SSH agent"
    global_desktopSettings_sshAgentEnabled = true;
  };
  # My only authorized key, held by Bitwarden
  signingKey = ../../ssh.pub;
in
{
  home.packages = [ pkgs.bitwarden-desktop ];

  xdg.autostart = {
    enable = true;
    entries = [ "${pkgs.bitwarden-desktop}/share/applications/bitwarden.desktop" ];
  };

  # Shells and GUI apps (e.g. VS Code). NixOS hosts must also disable gcr-ssh-agent, which sets its own socket.
  home.sessionVariables.SSH_AUTH_SOCK = sock;
  systemd.user.sessionVariables.SSH_AUTH_SOCK = sock;

  # Other distros: mask their gcr-ssh-agent, which overwrites SSH_AUTH_SOCK in the user manager at login
  xdg.configFile = lib.mkIf config.targets.genericLinux.enable (
    lib.genAttrs [ "systemd/user/gcr-ssh-agent.socket" "systemd/user/gcr-ssh-agent.service" ] (_: {
      source = config.lib.file.mkOutOfStoreSymlink "/dev/null";
    })
  );

  # Bitwarden caches its state in memory, so a running instance only picks this up after a restart
  # (or overwrites it before then); the next activation merges it again.
  home.activation.bitwardenSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    dir=${config.xdg.configHome}/Bitwarden
    data=$dir/data.json
    run install -d -m 700 "$dir"
    [ -s "$data" ] || run sh -c "umask 077 && echo '{}' > '$data'"
    merged=$(${lib.getExe pkgs.jq} --argjson m ${lib.escapeShellArg (builtins.toJSON managedSettings)} '. + $m' "$data")
    # Write beside it and rename, as Bitwarden does; the file also holds encrypted vault keys
    run sh -c 'umask 077 && printf "%s\n" "$1" > "$2.tmp-hm" && mv "$2.tmp-hm" "$2"' _ "$merged" "$data"
  '';

  programs.git = {
    signing = {
      format = "ssh";
      key = "${signingKey}";
      signByDefault = true;
    };
    # Lets `git log --show-signature` verify my own commits locally
    settings.gpg.ssh.allowedSignersFile = toString (
      pkgs.writeText "allowed-signers" ''
        ${config.programs.git.settings.user.email} namespaces="git" ${lib.fileContents signingKey}
      ''
    );
  };
}
