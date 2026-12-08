{ pkgs, ... }: {
  # Extra boot menu entry with the 6.12 LTS kernel; the default entry keeps
  # the regular kernel. Pick "kernel-6.12" at boot for Construct 2 (Bottles):
  # its embedded V8 engine crashes under Wine 11 on newer kernels whenever it
  # loads plugin/behavior definitions (null read in html5.exporter.dll).
  specialisation.kernel-6_12.configuration = {
    system.nixos.tags = [ "kernel-6.12" ];
    boot.kernelPackages = pkgs.linuxPackages_6_12;
  };
}
