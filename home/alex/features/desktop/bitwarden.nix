# Bitwarden desktop, also used as the SSH agent: keys live in the vault and git signs commits with them.
# The agent only answers while Bitwarden is running and unlocked (Settings > "Enable SSH agent").
{ config, pkgs, ... }:
let
  sock = "${config.home.homeDirectory}/.bitwarden-ssh-agent.sock";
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

  programs.git = {
    signing = {
      format = "ssh";
      signByDefault = true;
    };
    # Sign with the first key in the agent, so no key is pinned here
    settings.gpg.ssh.defaultKeyCommand = "ssh-add -L";
  };
}
