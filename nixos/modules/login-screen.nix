# Login screen (SDDM) background from the desktop templates
# (home-manager/modules/wms/templates).
#
#   custom.loginScreen.template = null;     follow the desktop: whenever gibekkk applies a template
#                                           (switcher popup, `desktop-template`, or home.nix), its
#                                           still is copied to /var/lib/desktop-template/login.png,
#                                           which is what SDDM shows
#   custom.loginScreen.template = "<id>";   always that template's still
{ config, lib, pkgs, ... }:
let
  cfg = config.custom.loginScreen;
  templates = import ../../home-manager/modules/wms/templates/templates.nix { inherit lib; };
  dir = "/var/lib/desktop-template";
  background =
    if cfg.template == null then "${dir}/login.png"
    else "${templates.${cfg.template}.still}";
in
{
  options.custom.loginScreen = {
    template = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum (builtins.attrNames templates));
      default = null;
      example = "furina-rain";
      description = "Template whose still the login screen shows; null = follow the desktop template.";
    };
    user = lib.mkOption {
      type = lib.types.str;
      default = "gibekkk";
      description = "User whose desktop template the login screen follows (owns ${dir}).";
    };
    initialTemplate = lib.mkOption {
      type = lib.types.enum (builtins.attrNames templates);
      default = "furina-night-sea";
      description = "Shown when following, until a template is applied for the first time.";
    };
  };

  config = {
    # The folder belongs to the user, so desktop-template can replace login.png without root;
    # SDDM only needs to read it. "C" copies the initial image only if there is none yet.
    systemd.tmpfiles.rules = lib.optionals (cfg.template == null) [
      "d ${dir} 0755 ${cfg.user} users -"
      "C ${dir}/login.png - - - - ${templates.${cfg.initialTemplate}.still}"
    ];

    # SDDM reads theme.conf.user next to the Breeze theme's theme.conf; it lands in
    # /run/current-system/sw/share/sddm/themes/breeze.
    environment.systemPackages = [
      (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
        [General]
        background=${background}
      '')
    ];
  };
}
