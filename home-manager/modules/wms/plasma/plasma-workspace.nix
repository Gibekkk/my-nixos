{ config, ... }:
{
  programs.plasma = {
    startup.startupScript."desktop-one" = {
      text = ''
        (sleep 2; dbus-send --session --dest=org.kde.KWin --type=method_call /KWin org.kde.KWin.setCurrentDesktop int32:1) &
      '';
      runAlways = true;
      priority = 8;
    };

    workspace = {
      lookAndFeel = "org.kde.breezedark.desktop";
      colorScheme = "BreezeDark";
    };

    # Laptop touchpad (IDs from /proc/bus/input/devices, in hex).
    input.touchpads = [
      {
        name = "SynPS/2 Synaptics TouchPad";
        vendorId = "0002";
        productId = "0007";
        naturalScroll = true;
      }
    ];

    # Shortcuts with Shift + a number key must be written with the symbol that
    # Shift produces (US layout: 1-5 -> ! @ # $ %). KWin treats Shift as used up
    # by the symbol, so "Meta+Shift+1" never matches; "Meta+!" is the same keys.
    shortcuts = {
      "KDE Keyboard Layout Switcher"."Switch to Last-Used Keyboard Layout" = [ ];
      "KDE Keyboard Layout Switcher"."Switch to Next Keyboard Layout" = [ ];
      kaccess."Toggle Screen Reader On and Off" = [ ];
      kmix.decrease_microphone_volume = ["Microphone Volume Down" "Meta+Shift+S"];
      kmix.decrease_volume = ["Volume Down" "Alt+Shift+S"];
      kmix.decrease_volume_small = [ ];
      kmix.increase_microphone_volume = ["Microphone Volume Up" "Meta+Shift+W"];
      kmix.increase_volume = ["Alt+Shift+W" "Volume Up"];
      kmix.increase_volume_small = [ ];
      kmix.mic_mute = ["Meta+Shift+X" "Microphone Mute"];
      kmix.mute = ["Volume Mute" "Alt+Shift+X"];
      ksmserver."Halt Without Confirmation" = [ ];
      ksmserver."Lock Session" = ["Meta+L" "Screensaver"];
      ksmserver."Log Out" = "Ctrl+Alt+Del";
      ksmserver."Log Out Without Confirmation" = [ ];
      ksmserver.LogOut = [ ];
      ksmserver.Reboot = [ ];
      ksmserver."Reboot Without Confirmation" = [ ];
      ksmserver."Shut Down" = [ ];
      kwin."Activate Window Demanding Attention" = [ ];
      kwin."Cycle Overview" = [ ];
      kwin."Cycle Overview Opposite" = [ ];
      kwin."Decrease Opacity" = [ ];
      kwin."Edit Tiles" = [ ];
      kwin.Expose = [ ];
      kwin.ExposeAll = [ ];
      kwin.ExposeClass = [ ];
      kwin.ExposeClassCurrentDesktop = [ ];
      kwin."Grid View" = "Meta+Shift+Tab";
      kwin."Increase Opacity" = [ ];
      kwin."Kill Window" = "Meta+Q";
      kwin."Move Tablet to Next LogicalOutput" = [ ];
      kwin.MoveMouseToCenter = [ ];
      kwin.MoveMouseToFocus = [ ];
      kwin.MoveZoomDown = [ ];
      kwin.MoveZoomLeft = [ ];
      kwin.MoveZoomRight = [ ];
      kwin.MoveZoomUp = [ ];
      kwin.Overview = "Meta+Tab";
      kwin."Setup Window Shortcut" = [ ];
      kwin."Show Desktop" = "Meta+D";
      kwin."Switch One Desktop Down" = [ ];
      kwin."Switch One Desktop Up" = [ ];
      kwin."Switch One Desktop to the Left" = "Alt+A";
      kwin."Switch One Desktop to the Right" = "Alt+D";
      kwin."Switch Window Down" = [ ];
      kwin."Switch Window Left" = [ ];
      kwin."Switch Window Right" = [ ];
      kwin."Switch Window Up" = [ ];
      kwin."Switch to Desktop 1" = [ "Meta+1" ];
      kwin."Switch to Desktop 10" = [ ];
      kwin."Switch to Desktop 11" = [ ];
      kwin."Switch to Desktop 12" = [ ];
      kwin."Switch to Desktop 13" = [ ];
      kwin."Switch to Desktop 14" = [ ];
      kwin."Switch to Desktop 15" = [ ];
      kwin."Switch to Desktop 16" = [ ];
      kwin."Switch to Desktop 17" = [ ];
      kwin."Switch to Desktop 18" = [ ];
      kwin."Switch to Desktop 19" = [ ];
      kwin."Switch to Desktop 2" =[ "Meta+2" ];
      kwin."Switch to Desktop 20" = [ ];
      kwin."Switch to Desktop 21" = [ ];
      kwin."Switch to Desktop 22" = [ ];
      kwin."Switch to Desktop 23" = [ ];
      kwin."Switch to Desktop 24" = [ ];
      kwin."Switch to Desktop 25" = [ ];
      kwin."Switch to Desktop 3" =[ "Meta+3" ];
      kwin."Switch to Desktop 4" = [ "Meta+4" ];
      kwin."Switch to Desktop 5" = [ "Meta+5" ];
      kwin."Switch to Desktop 6" = [ ];
      kwin."Switch to Desktop 7" = [ ];
      kwin."Switch to Desktop 8" = [ ];
      kwin."Switch to Desktop 9" = [ ];
      kwin."Switch to Next Desktop" = [ ];
      kwin."Switch to Next Screen" = [ ];
      kwin."Switch to Previous Desktop" = [ ];
      kwin."Switch to Previous Screen" = [ ];
      kwin."Switch to Screen 0" = [ ];
      kwin."Switch to Screen 1" = [ ];
      kwin."Switch to Screen 2" = [ ];
      kwin."Switch to Screen 3" = [ ];
      kwin."Switch to Screen 4" = [ ];
      kwin."Switch to Screen 5" = [ ];
      kwin."Switch to Screen 6" = [ ];
      kwin."Switch to Screen 7" = [ ];
      kwin."Switch to Screen Above" = [ ];
      kwin."Switch to Screen Below" = [ ];
      kwin."Switch to Screen to the Left" = [ ];
      kwin."Switch to Screen to the Right" = [ ];
      kwin."Toggle Night Color" = [ ];
      kwin."Toggle Window Raise/Lower" = [ ];
      kwin."Walk Through Windows" = "Alt+Tab";
      kwin."Walk Through Windows (Reverse)" = "Alt+Shift+Tab";
      kwin."Walk Through Windows Alternative" = [ ];
      kwin."Walk Through Windows Alternative (Reverse)" = [ ];
      kwin."Walk Through Windows of Current Application" = [ ];
      kwin."Walk Through Windows of Current Application (Reverse)" = [ ];
      kwin."Walk Through Windows of Current Application Alternative" = [ ];
      kwin."Walk Through Windows of Current Application Alternative (Reverse)" = [ ];
      kwin."Window Above Other Windows" = [ "Meta+W" ];
      kwin."Window Below Other Windows" = [ ];
      kwin."Window Close" = "Alt+Q";
      kwin."Window Custom Quick Tile Bottom" = [ ];
      kwin."Window Custom Quick Tile Left" = [ ];
      kwin."Window Custom Quick Tile Right" = [ ];
      kwin."Window Custom Quick Tile Top" = [ ];
      kwin."Window Fullscreen" = "Alt+F";
      kwin."Window Grow Horizontal" = [ ];
      kwin."Window Grow Vertical" = [ ];
      kwin."Window Lower" = [ ];
      kwin."Window Maximize" = "Meta+F";
      kwin."Window Maximize Horizontal" = [ ];
      kwin."Window Maximize Vertical" = [ ];
      kwin."Window Minimize" = "Meta+Shift+D";
      kwin."Window Move" = [ ];
      kwin."Window Move Center" = [ ];
      kwin."Window No Border" = [ ];
      kwin."Window On All Desktops" = [ "Meta+X" ];
      kwin."Window One Desktop Down" = [ ];
      kwin."Window One Desktop Up" = [ ];
      kwin."Window One Desktop to the Left" = "Alt+Shift+A";
      kwin."Window One Desktop to the Right" = "Alt+Shift+D";
      kwin."Window One Screen Down" = [ ];
      kwin."Window One Screen Up" = [ ];
      kwin."Window One Screen to the Left" = "Meta+Ctrl+A";
      kwin."Window One Screen to the Right" = "Meta+Ctrl+D";
      kwin."Window Operations Menu" = [ ];
      kwin."Window Pack Down" = [ ];
      kwin."Window Pack Left" = [ ];
      kwin."Window Pack Right" = [ ];
      kwin."Window Pack Up" = [ ];
      kwin."Window Quick Tile Bottom" = [ ];
      kwin."Window Quick Tile Bottom Left" = [ ];
      kwin."Window Quick Tile Bottom Right" = [ ];
      kwin."Window Quick Tile Left" = [ ];
      kwin."Window Quick Tile Right" = [ ];
      kwin."Window Quick Tile Top" = [ ];
      kwin."Window Quick Tile Top Left" = [ ];
      kwin."Window Quick Tile Top Right" = [ ];
      kwin."Window Raise" = [ ];
      kwin."Window Resize" = [ ];
      kwin."Window Shrink Horizontal" = [ ];
      kwin."Window Shrink Vertical" = [ ];
      kwin."Window to Desktop 1" = [ "Meta+!" ];  # Meta+Shift+1
      kwin."Window to Desktop 10" = [ ];
      kwin."Window to Desktop 11" = [ ];
      kwin."Window to Desktop 12" = [ ];
      kwin."Window to Desktop 13" = [ ];
      kwin."Window to Desktop 14" = [ ];
      kwin."Window to Desktop 15" = [ ];
      kwin."Window to Desktop 16" = [ ];
      kwin."Window to Desktop 17" = [ ];
      kwin."Window to Desktop 18" = [ ];
      kwin."Window to Desktop 19" = [ ];
      kwin."Window to Desktop 2" = [ "Meta+@" ];  # Meta+Shift+2
      kwin."Window to Desktop 20" = [ ];
      kwin."Window to Desktop 21" = [ ];
      kwin."Window to Desktop 22" = [ ];
      kwin."Window to Desktop 23" = [ ];
      kwin."Window to Desktop 24" = [ ];
      kwin."Window to Desktop 25" = [ ];
      kwin."Window to Desktop 3" = [ "Meta+#" ];  # Meta+Shift+3
      kwin."Window to Desktop 4" = [ "Meta+$" ];  # Meta+Shift+4
      kwin."Window to Desktop 5" = [ "Meta+%" ];  # Meta+Shift+5
      kwin."Window to Desktop 6" = [ ];
      kwin."Window to Desktop 7" = [ ];
      kwin."Window to Desktop 8" = [ ];
      kwin."Window to Desktop 9" = [ ];
      kwin."Window to Next Desktop" = [ ];
      kwin."Window to Next Screen" = [ ];
      kwin."Window to Previous Desktop" = [ ];
      kwin."Window to Previous Screen" = [ ];
      kwin."Window to Screen 0" = [ ];
      kwin."Window to Screen 1" = [ ];
      kwin."Window to Screen 2" = [ ];
      kwin."Window to Screen 3" = [ ];
      kwin."Window to Screen 4" = [ ];
      kwin."Window to Screen 5" = [ ];
      kwin."Window to Screen 6" = [ ];
      kwin."Window to Screen 7" = [ ];
      kwin.disableInputCapture = [ ];
      kwin.view_actual_size = "Meta+Ctrl+Shift+X";
      kwin.view_zoom_in = "Meta+Ctrl+Shift+W";
      kwin.view_zoom_out = "Meta+Ctrl+Shift+S";
      mediacontrol.mediavolumedown = [ ];
      mediacontrol.mediavolumeup = [ ];
      mediacontrol.nextmedia = ["Alt+2" "Media Next"];
      mediacontrol.pausemedia = "Media Pause";
      mediacontrol.playmedia = [ ];
      mediacontrol.playpausemedia = ["Media Play" "Alt+3"];
      mediacontrol.previousmedia = ["Media Previous" "Alt+1"];
      mediacontrol.seekbackwardmedia = ["Alt+!" "Media Rewind"];  # Alt+Shift+1
      mediacontrol.seekbackwardmedialong = [ ];
      mediacontrol.seekforwardmedia = ["Media Fast Forward" "Alt+@"];  # Alt+Shift+2
      mediacontrol.seekforwardmedialong = [ ];
      mediacontrol.stopmedia = "Media Stop";
      org_kde_powerdevil."Decrease Keyboard Brightness" = "Keyboard Brightness Down";
      org_kde_powerdevil."Decrease Screen Brightness" = ["Ctrl+Alt+S" "Monitor Brightness Down"];
      org_kde_powerdevil."Decrease Screen Brightness Small" = "Shift+Monitor Brightness Down";
      org_kde_powerdevil.Hibernate = "Hibernate";
      org_kde_powerdevil."Increase Keyboard Brightness" = "Keyboard Brightness Up";
      org_kde_powerdevil."Increase Screen Brightness" = ["Monitor Brightness Up" "Ctrl+Alt+W"];
      org_kde_powerdevil."Increase Screen Brightness Small" = "Shift+Monitor Brightness Up";
      org_kde_powerdevil.PowerDown = "Power Down";
      org_kde_powerdevil.PowerOff = "Power Off";
      org_kde_powerdevil.Sleep = "Sleep";
      org_kde_powerdevil."Toggle Keyboard Backlight" = "Keyboard Light On/Off";
      org_kde_powerdevil."Turn Off Screen" = [ ];
      org_kde_powerdevil.powerProfile = ["Battery" "Meta+Ctrl+X"];
      plasmashell."Slideshow Wallpaper Next Image" = [ ];
      plasmashell."activate application launcher" = "Meta";
      plasmashell."activate task manager entry 1" = [ ];
      plasmashell."activate task manager entry 10" = [ ];
      plasmashell."activate task manager entry 2" = [ ];
      plasmashell."activate task manager entry 3" = [ ];
      plasmashell."activate task manager entry 4" = [ ];
      plasmashell."activate task manager entry 5" = [ ];
      plasmashell."activate task manager entry 6" = [ ];
      plasmashell."activate task manager entry 7" = [ ];
      plasmashell."activate task manager entry 8" = [ ];
      plasmashell."activate task manager entry 9" = [ ];
      plasmashell.clear-history = [ ];
      plasmashell.clipboard_action = [ ];
      plasmashell.cycle-panels = [ ];
      plasmashell.cycleNextAction = [ ];
      plasmashell.cyclePrevAction = [ ];
      plasmashell.edit_clipboard = [ ];
      plasmashell."manage activities" = [ ];
      plasmashell."next activity" = [ ];
      plasmashell."previous activity" = [ ];
      plasmashell.repeat_action = [ ];
      plasmashell."show dashboard" = [ ];
      plasmashell.show-barcode = [ ];
      plasmashell.show-on-mouse-pos = "Meta+V";
      plasmashell."switch to next activity" = [ ];
      plasmashell."switch to previous activity" = [ ];
      plasmashell."toggle do not disturb" = [ ];
      # Main browser (custom.browser in default-apps.nix; the guest profile
      # does not define it and keeps Firefox)
      "services/${(config.custom.browser or { desktopFile = "firefox.desktop"; }).desktopFile}"._launch = "Alt+F1";
       "services/codium.desktop"._launch = "Alt+V";
      "services/nixpaper.desktop"._launch = "Meta+C";   # wallpaper picker (wms/nixpaper.nix)
      "services/zapfast.desktop"._launch = "Alt+C";
      "services/kcalc.desktop"._launch = "Alt+4";
      "services/org.kde.konsole.desktop".NewTab = [ ];
      "services/org.kde.konsole.desktop".NewWindow = [ ];
      "services/org.kde.konsole.desktop"._launch = "Alt+F2";
      "services/org.kde.krunner.desktop".RunClipboard = [ ];
      "services/org.kde.krunner.desktop"._launch = "Meta+R";
      "services/org.kde.kwrite.desktop"._launch = "Alt+F3";
      "services/org.kde.plasma-systemmonitor.desktop"._launch = "Shift+Esc";
      "services/org.kde.plasma.emojier.desktop"._launch = "Meta+.";
      "services/org.kde.spectacle.desktop".ActiveWindowScreenShot = "Ctrl+Ins";
      "services/org.kde.spectacle.desktop".CurrentMonitorScreenShot = [ ];
      "services/org.kde.spectacle.desktop".FullScreenScreenShot = "Shift+Ins";
      "services/org.kde.spectacle.desktop".OpenWithoutScreenshot = [ ];
      "services/org.kde.spectacle.desktop".RecordRegion = "Alt+R";
      "services/org.kde.spectacle.desktop".RecordScreen = "Alt+Shift+R";
      "services/org.kde.spectacle.desktop".RecordWindow = "Ctrl+Alt+R";
      "services/org.kde.spectacle.desktop".RectangularRegionScreenShot = "Ins";
      "services/org.kde.spectacle.desktop".WindowUnderCursorScreenShot = [ ];
      "services/org.kde.spectacle.desktop"._launch = [ ];
      "services/systemsettings.desktop"._launch = "Meta+S";
    };

    configFile = {
      ksmserverrc.General.confirmLogout = false;
      ksmserverrc.General.loginMode = "emptySession";
      kiorc.Confirmations.ConfirmDelete = true;
      kwinrc.Desktops.Number = 5;
      kwinrc.Desktops.Rows = 1;
      kwinrc.Windows.RollOverDesktops = true;

      kwinrc.TabBox.LayoutName = "flipswitch";
      kwinrc.TabBox.ShowTabBox = false;

      kwinrc.Plugins.slidebackEnabled = true;
      kwinrc.Plugins.wobblywindowsEnabled = true;
      kwinrc.MouseBindings = {
        CommandAll1 = "Activate, raise and move";    # Meta + left drag
        CommandAll3 = "Resize";  # Meta + right drag
      };
      kwinrc."Effect-slide".SlideBackground = false;
    };

    fonts = {
      general     = { family = "Biscuit Glitch"; pointSize = 10; };
      small       = { family = "Biscuit Glitch"; pointSize = 8; };
      toolbar     = { family = "Biscuit Glitch"; pointSize = 10; };
      menu        = { family = "Biscuit Glitch"; pointSize = 10; };
      windowTitle = { family = "Biscuit Glitch"; pointSize = 10; };
      # leave fixedWidth on a monospace font so terminals and code stay readable
      fixedWidth  = { family = "JetBrains Mono"; pointSize = 10; };
    };
  };
}
