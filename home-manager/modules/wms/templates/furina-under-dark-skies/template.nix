# Furina in a field of grass under a stormy night sky.
#   live.mp4         the video wallpaper
#   first-frame.png  its first frame: static wallpaper, lock screen and login screen
{
  name = "Furina · Under Dark Skies";
  description = "Furina in tall grass under storm clouds, a grass stem in her mouth.";

  video = ./live.mp4;
  still = ./first-frame.png;

  videoPlugin = { };

  # She stands in the middle with open sky on both sides, so the date and the
  # clock keep their usual places; slightly cooler colours, ring around her head.
  clock = {
    note = "Clock on both sides, ring around her head";
    top = 72;
    ink = "#e4ecf7";
    accent = "#9fc3ef";
    ring = { x = 950; y = 330; radius = 520; arcs = [ [ 176 200 ] [ 300 324 ] ]; };
  };
}
