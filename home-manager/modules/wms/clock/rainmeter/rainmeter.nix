# Rainmeter clock: Plasma desktop widget redrawn from conky's clock.lua.
# The scene is laid out in a 1920x1080 design space and drawn by two widgets (date block and
# time block), each showing its part, so the rest of the desktop stays clickable.
# desktop-template (wms/switcher) adds the two widgets with the template's layout
# (wms/templates/*/template.nix, `clock`); this module only installs the widget.
{ pkgs, ... }:
let
  pluginId = "org.gibekkk.rainmeter";

  # Reads the same /proc and /sys files as conky's clock.lua (see stats.sh)
  stats = pkgs.writeShellApplication {
    name = "rainmeter-stats";
    text = builtins.readFile ./stats.sh;
  };

  # The Plasma widget (QML), with the stats command filled in
  plasmoid = pkgs.runCommand "rainmeter-plasmoid" { } ''
    cp -r ${./plasmoid} $out
    chmod -R u+w $out
    substituteInPlace $out/contents/ui/main.qml \
      --replace-fail '@STATS@' '${stats}/bin/rainmeter-stats'
  '';
in
{
  # Always installed, so it can also be added by hand from "Add Widgets"
  xdg.dataFile."plasma/plasmoids/${pluginId}".source = plasmoid;
}
