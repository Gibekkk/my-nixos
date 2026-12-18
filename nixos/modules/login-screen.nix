# Login screen (SDDM) background: follows the wallpaper picked in Nixpaper
# (home-manager/modules/wms/nixpaper.nix). Whenever gibekkk applies a wallpaper, its still is copied
# to /var/lib/nixpaper/login.png (a folder gibekkk owns, so no root needed), which SDDM shows.
{ inputs, ... }: {
  imports = [ inputs.nixpaper.nixosModules.default ];

  services.nixpaper.loginScreen = {
    enable = true;
    user = "gibekkk";
    # shown until a wallpaper is applied for the first time
    initialImage = ../../home-manager/modules/wms/wallpapers/furina-night-sea/first-frame.png;
    # image = ...;   # or: always this picture, whatever the wallpaper
  };
}
