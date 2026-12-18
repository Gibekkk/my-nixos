# Switching between desktop templates:
#   desktop-template   command (./desktop-template.py): list / status / apply / daemon
#   the daemon         applies the template at login and after every `hms`, and switches between
#                      video and still image when the power profile changes (wallpaperMode "power")
#   the panel widget   popup listing every template (./widget), added to the panel in
#                      wms/plasma/plasma-panel.nix
{ config, lib, pkgs, ... }:
let
  tool = pkgs.writeShellApplication {
    name = "desktop-template";
    runtimeInputs = with pkgs; [
      python3
      systemd                # busctl, systemctl
      glib.bin               # gdbus (power profile changes)
      kdePackages.kconfig    # kwriteconfig6 (lock screen)
    ];
    text = ''
      exec python3 ${./desktop-template.py} "$@"
    '';
  };
  widgetId = "org.gibekkk.desktoptemplate";
in
{
  home.packages = [ tool ];

  # stable paths for the panel widget, which can't know the store path of the current generation
  xdg.dataFile."desktop-template/bin/desktop-template".source = "${tool}/bin/desktop-template";
  xdg.dataFile."plasma/plasmoids/${widgetId}".source = ./widget;

  systemd.user.services.desktop-template = {
    Unit = {
      Description = "Apply the desktop template (wallpaper, lock/login screen, clock); follow the power profile";
      After = [ "graphical-session.target" "plasma-plasmashell.service" ];
      PartOf = [ "graphical-session.target" ];
      # restarted by `hms` when the templates or settings change, so they apply right away
      X-Restart-Triggers = [ "${config.xdg.dataFile."desktop-template/templates.json".source}" ];
    };
    Service = {
      ExecStart = "${tool}/bin/desktop-template daemon";
      Restart = "always";
      RestartSec = 5;
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };
}
