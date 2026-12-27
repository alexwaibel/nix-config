# GUI apps (Flatpaks on Pop!_OS)
{ inputs, pkgs, ... }:
{
  home.packages = with pkgs; [
    bolt-launcher
    cosmic-ext-tweaks
    discord
    inputs.nixpkgs-logseq.legacyPackages.${pkgs.stdenv.hostPlatform.system}.logseq-og
    runelite
    spotify
  ];
}
