{ pkgs, ... }: {
  # Use the 6.12 LTS kernel instead of the newer default. Construct 2 (in
  # Bottles) crashes under Wine 11 on newer kernels whenever its embedded V8
  # engine loads plugin/behavior definitions (null read in
  # html5.exporter.dll); 6.12 avoids it.
  boot.kernelPackages = pkgs.linuxPackages_6_12;
}
