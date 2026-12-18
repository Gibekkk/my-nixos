# The desktop's look, separate from the Plasma setup in ./plasma:
#   ./templates   one folder per wallpaper: video, first frame, plugin settings, clock layout
#   ./wallpaper   the video wallpaper plugin
#   ./lockscreen  lock screen behaviour (its picture follows the template)
#   ./clock       desktop clock (rainmeter widget or conky)
#   ./switcher    the `desktop-template` command and the panel popup to switch templates
#
# Each choice below is either set here (applied at every login and `hms`) or null: then you
# pick it in the switcher popup / `desktop-template apply`, and the choice is remembered.
# The login screen follows the template too (nixos/modules/login-screen.nix).
{ config, lib, pkgs, ... }:
let
  cfg = config.custom.desktop;
  templates = import ./templates/templates.nix { inherit lib; };

  # conky is a custom build from nixos-unstable's recipe (a large download), so the switcher only
  # offers it when it is installed (see clock/conky)
  conky = cfg.clock == "conky" || (cfg.clock == null && cfg.conky.enable);
  clocks = [ "rainmeter" ] ++ lib.optional conky "conky" ++ [ "none" ];

  # Everything desktop-template needs, read at run time from
  # ~/.local/share/desktop-template/templates.json ("${...}" copies each file into the store)
  manifest = pkgs.writeText "desktop-templates.json" (builtins.toJSON {
    declared = { inherit (cfg) template wallpaperMode clock; };
    fallback = cfg.fallback;
    inherit clocks;
    screenWidth = cfg.screenWidth;
    videoPlugin = "luisbocanegra.smart.video.wallpaper.reborn";
    clockPlugin = "org.gibekkk.rainmeter";
    loginImage = "/var/lib/desktop-template/login.png";
    templates = lib.mapAttrs (_: t: {
      inherit (t) name description videoPlugin;
      video = "${t.video}";
      still = "${t.still}";
      clockNote = t.clock.note;
      clock = builtins.removeAttrs t.clock [ "note" ];
    }) templates;
  });

  ids = builtins.attrNames templates;
in
{
  imports = [
    ./wallpaper/wallpaper.nix
    ./lockscreen/lockscreen.nix
    ./clock/clock.nix
    ./switcher/switcher.nix
  ];

  options.custom.desktop = {
    template = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum ids);
      default = null;
      example = "furina-rain";
      description = ''
        Desktop template (a folder in wms/templates): wallpaper, lock screen, login screen and
        clock layout. null: chosen in the switcher popup (or `desktop-template apply --template`).
      '';
    };

    wallpaperMode = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ "power" "live" "static" ]);
      default = null;
      description = ''
        "power"  video on the performance power profile, still image on balanced / power-saver
        "live"   always the video
        "static" always the still image (the video's first frame)
        null: chosen in the switcher popup.
      '';
    };

    clock = lib.mkOption {
      type = lib.types.nullOr (lib.types.enum [ "rainmeter" "conky" "none" ]);
      default = null;
      description = ''
        "rainmeter" Plasma desktop widget, "conky" the conky overlay, "none" no clock.
        null: chosen in the switcher popup (conky is offered there with conky.enable).
      '';
    };

    conky.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = ''
        With clock = null: also install conky so the switcher can pick it. Off by default because
        conky is built from nixos-unstable's recipe (a large download plus a compile).
      '';
    };

    fallback = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { template = "furina-night-sea"; wallpaperMode = "power"; clock = "rainmeter"; };
      description = "Used for a null setting until something is picked in the switcher.";
    };

    screenWidth = lib.mkOption {
      type = lib.types.int;
      default = 1920;
      description = "Screen width in pixels; the 1920x1080 clock layouts are scaled to it.";
    };
  };

  config = {
    assertions = [{
      assertion = builtins.hasAttr cfg.fallback.template templates;
      message = "custom.desktop.fallback.template: no template folder named ${cfg.fallback.template}";
    }];

    xdg.dataFile."desktop-template/templates.json".source = manifest;
  };
}
