# YubiKey smart card (PIV/CCID) access, needed by age-plugin-yubikey for sops-nix; ykman for managing keys
{ pkgs, ... }:
{
  services.pcscd.enable = true;
  environment.systemPackages = [ pkgs.yubikey-manager ];
}
