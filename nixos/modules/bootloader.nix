{
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.initrd.kernelModules = [ "amdgpu" ];
  boot.kernelParams = [
    "psmouse.synaptics_intertouch=0"
    "amdgpu.si_support=1"
    "amdgpu.cik_support=1"
    "radeon.si_support=0"
    "radeon.cik_support=0"
  ];
  boot.loader.systemd-boot.graceful = true;
  # Keep the last 10 generations in the boot menu so /boot (1 GB) never fills
  boot.loader.systemd-boot.configurationLimit = 10;
}
