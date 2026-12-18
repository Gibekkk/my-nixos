# Values every template starts from; a template's template.nix only lists what it changes.
{
  # Smart Video Wallpaper Reborn settings ("extension config"), as written to
  # plasma-org.kde.plasma.desktop-appletsrc
  videoPlugin = {
    PauseMode = 0;               # keep playing when windows cover the desktop
    BatteryPausesVideo = false;  # keep playing when the battery is low
    ChangeWallpaperMode = 0;     # never switch to another video
  };

  # Desktop clock layout (rainmeter widget and conky), in 1920x1080 design pixels.
  clock = {
    note = "";             # one line shown in the switcher
    left = 84;             # left edge of the date block
    top = 64;              # shared top line (cap tops)
    bottom = 470;          # shared bottom line (year and AM/PM baselines)
    right = 1840;          # right edge of the time block
    statsGap = 70;         # bottom line -> first stats row
    statsRow = 64;         # stats row spacing
    statsColumns = 2;      # 2 columns x 3 rows, or 3 x 2
    statsColumnStep = 170;
    ink = "#e6f2ff";       # main colour
    accent = "#99ccfa";    # minutes, labels and rules
    # ring around the girl: centre, radius and the visible arcs in degrees
    # (0 = right, clockwise); null = no ring. Arcs only show inside the two
    # clock widgets, so keep them near the date or time block.
    ring = null;
  };
}
