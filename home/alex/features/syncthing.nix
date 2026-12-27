{
  services.syncthing = {
    enable = true;
    # Devices and folders are paired in the web UI (http://127.0.0.1:8384), so don't delete them on restart
    overrideDevices = false;
    overrideFolders = false;
  };
}
