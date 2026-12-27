{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.steam = {
    enable = true;
    # On PRIME offload laptops, run Steam (and so every game it launches) on the NVIDIA GPU
    # instead of setting `nvidia-offload %command%` per game. The GPU stays awake while Steam is open.
    package = lib.mkIf config.hardware.nvidia.prime.offload.enable (
      pkgs.steam.override {
        extraEnv = {
          __NV_PRIME_RENDER_OFFLOAD = "1";
          __NV_PRIME_RENDER_OFFLOAD_PROVIDER = "NVIDIA-G0";
          __GLX_VENDOR_LIBRARY_NAME = "nvidia";
          __VK_LAYER_NV_optimus = "NVIDIA_only";
        };
      }
    );
  };
}
