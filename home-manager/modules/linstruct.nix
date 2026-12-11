{ pkgs, inputs, ... }: {
  # Linstruct (github:Gibekkk/linstruct): native Linux editor for Construct 2
  # projects (.capx / .caproj), with a menu entry and file associations.
  home.packages = [ inputs.linstruct.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
