# Loads every template folder next to this file:
#   { <folder name> = { name, description, video, still, videoPlugin, clock }; }
# with ./defaults.nix filled in. A folder counts as a template when it has a template.nix,
# so adding a wallpaper is: new folder with live.mp4, first-frame.png and template.nix.
# Used by wms/desktop.nix (Home Manager) and nixos/modules/login-screen.nix.
{ lib }:
let
  defaults = import ./defaults.nix;
  isTemplate = name: type: type == "directory" && builtins.pathExists (./. + "/${name}/template.nix");
  load = name: _:
    let t = import (./. + "/${name}/template.nix");
    in t // {
      videoPlugin = defaults.videoPlugin // (t.videoPlugin or { });
      clock = defaults.clock // (t.clock or { });
    };
in
lib.mapAttrs load (lib.filterAttrs isTemplate (builtins.readDir ./.))
