# Wallpapers, desktop clock, lock screen and login screen: Nixpaper (github:Gibekkk/nixpaper).
#
# Each folder in ./wallpapers is one wallpaper: wallpaper.json (its id, name and clock preset),
# live.mp4 and first-frame.png (the still: static wallpaper, lock and login screen). Applying one
# sets all of them together, and the clock moves and recolours to suit the picture.
#
# Open Nixpaper with Super+C (or from the menu) to pick one, switch video/still, or turn the clock
# off. Import there (folder, .zip, or "New from a video") copies the wallpaper into ./wallpapers, so
# it becomes part of this config: commit it like any other file. Nixpaper reads ./wallpapers every
# time it starts and while it's open, so wallpapers added by hand show up without `hms`.
#
# The settings below are null = chosen in the app (and remembered). Set one to fix it here; the
# app then shows it as "set by Nix". The login screen side is in nixos/modules/login-screen.nix.
{ inputs, ... }: {
  imports = [
    inputs.nixpaper.homeManagerModules.default
    ./lockscreen/lockscreen.nix
  ];

  programs.nixpaper = {
    enable = true;

    # read at every start (a string, so it's used in place and imports land in this config)
    folders = [ "/home/shared/nix/home-manager/modules/wms/wallpapers" ];

    # a wallpaper id ("id" in its wallpaper.json): "furina-night-sea", "furina-rain",
    # "furina-under-dark-skies"
    wallpaper = null;
    # "power" (video on the performance profile, still otherwise), "live" or "static"
    wallpaperMode = null;
    # true / false: the desktop clock, laid out by the wallpaper's clock preset
    clock = null;

    # with the clock on, the desktop holds only the clock (so Plasma never pushes it around)
    clearDesktopWidgets = true;

    # Poppins and Cormorant Garamond are already installed system-wide (nixos/packages.nix)
    fonts = false;
  };
}
