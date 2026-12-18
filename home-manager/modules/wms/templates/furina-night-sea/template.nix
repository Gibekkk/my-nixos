# Furina by the sea at night (the original desktop).
#   live.mp4         the video wallpaper
#   first-frame.png  its first frame: static wallpaper, lock screen and login screen
{
  name = "Furina · Night Sea";
  description = "Furina by the sea at night, city lights on the water.";

  video = ./live.mp4;
  still = ./first-frame.png;

  # Settings for the video wallpaper plugin (Smart Video Wallpaper Reborn),
  # on top of ../defaults.nix
  videoPlugin = { };

  # Desktop clock, in 1920x1080 design pixels (see ../defaults.nix for every key).
  # These are the original values, unchanged.
  clock = {
    note = "Clock on both sides, ring around her face";
    ring = { x = 1010; y = 450; radius = 600; arcs = [ [ 179 203 ] [ 298 322 ] ]; };
  };
}
