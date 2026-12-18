# Furina asleep at a rainy window, a desk lamp beside her.
#   live.mp4         the video wallpaper
#   first-frame.png  its first frame: static wallpaper, lock screen and login screen
{
  name = "Furina · Rain";
  description = "Furina resting at a rainy window, a lamp glowing beside her.";

  video = ./live.mp4;
  still = ./first-frame.png;

  videoPlugin = { };

  # Bright sky: navy accents so the minutes and labels stay readable. The date
  # sits between the curtain and the window frame, a bit higher, with the stats
  # in 3 columns so they stay above the lamp. Ring around her, low on the screen.
  clock = {
    note = "Navy accents, stats above the lamp, ring around her";
    left = 300;
    top = 40;
    bottom = 446;
    right = 1816;
    statsGap = 64;
    statsRow = 56;
    statsColumns = 3;
    statsColumnStep = 150;
    ink = "#f5f9ff";
    accent = "#1d3a6b";
    ring = { x = 1180; y = 800; radius = 600; arcs = [ [ 196 220 ] [ 276 300 ] ]; };
  };
}
