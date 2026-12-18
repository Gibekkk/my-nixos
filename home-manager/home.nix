{ config, pkgs, ...}: {
  imports = [
    ./fish.nix
    ./modules/bundle.nix
    ./packages.nix
    ./modules/flatpak/flatpak.nix
  ];

  # Desktop look (home-manager/modules/wms/desktop.nix). Each setting is either fixed here or
  # null, and then chosen in the "Desktop Templates" panel popup (remembered across logins).
  custom.desktop = {
    # a folder in modules/wms/templates: "furina-night-sea", "furina-under-dark-skies", "furina-rain"
    template = null;
    # "power" (video on the performance profile, still otherwise), "live" or "static"
    wallpaperMode = null;
    # "rainmeter" (Plasma widget), "conky" (overlay) or "none"
    clock = null;
    # with clock = null, also offer conky in the popup (large download + compile)
    conky.enable = false;
  };

  home = {
    username = "gibekkk";
    homeDirectory = "/home/gibekkk";
    stateVersion = "26.05";
  };
}
