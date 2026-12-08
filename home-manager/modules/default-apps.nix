{ lib, pkgs, config, ... }:
let
  assign = app: types: lib.genAttrs types (_: app);
  browser = config.custom.browser;

  # Default handler for http/https links clicked in other apps (Vesktop,
  # ZapFast, Telegram, Wine/Bottles, ...). Spotify links go to the desktop app
  # through spotify-open (modules/spicetify.nix) so jam links join directly;
  # anything else, or a Spotify link spotify-open cannot handle, opens in the
  # browser set by custom.browser. Links clicked inside the browser stay there.
  #
  # Apps that hand us a link pass no Wayland activation token, so KWin would
  # only flash the browser in the taskbar. After opening the link, raise the
  # browser's most recently used window through a one-shot KWin script,
  # switching to its virtual desktop if it is on another one.
  focusBrowser = pkgs.writeText "link-router-focus.js" ''
    const re = new RegExp(${builtins.toJSON browser.windowClass}, "i");
    const wins = workspace.stackingOrder.filter(
      w => w.normalWindow && re.test(w.resourceClass));
    if (wins.length) {
      const w = wins[wins.length - 1];
      // Switch to the browser's virtual desktop first; activating a window
      // on another desktop does not reliably move there by itself.
      if (!w.onAllDesktops && w.desktops.length
          && !w.desktops.includes(workspace.currentDesktop))
        workspace.currentDesktop = w.desktops[0];
      if (w.minimized) w.minimized = false;
      workspace.raiseWindow(w);
      workspace.activeWindow = w;
    }
  '';
  kwin = "${pkgs.glib}/bin/gdbus call --session --dest org.kde.KWin";
  rewrites = lib.concatMapStrings (r: ''
      case "$url" in
        ${lib.escapeShellArg r.from}*) url=${lib.escapeShellArg r.to}"''${url#${lib.escapeShellArg r.from}}" ;;
      esac
  '') config.custom.linkRouter.rewrites;
  linkRouter = pkgs.writeShellScript "link-router" ''
    opened=0
    for url in "$@"; do
      ${rewrites}
      case "$url" in
        https://spotify.link/* | https://spotify.app.link/* | http*://open.spotify.com/*)
          if command -v spotify-open >/dev/null && spotify-open "$url"; then
            continue
          fi
          ;;
      esac
      ${browser.command} "$url" &
      opened=1
    done
    if [ "$opened" = 1 ]; then
      sleep 0.7
      ${kwin} --object-path /Scripting --method org.kde.kwin.Scripting.unloadScript link-router-focus >/dev/null 2>&1
      id=$(${kwin} --object-path /Scripting --method org.kde.kwin.Scripting.loadScript ${focusBrowser} link-router-focus 2>/dev/null | tr -dc 0-9)
      if [ -n "$id" ]; then
        ${kwin} --object-path /Scripting/Script$id --method org.kde.kwin.Script.run >/dev/null 2>&1
        sleep 0.3
        ${kwin} --object-path /Scripting --method org.kde.kwin.Scripting.unloadScript link-router-focus >/dev/null 2>&1
      fi
    fi
    wait
  '';

  videoTypes = [
    "video/mp4" "video/x-matroska" "video/webm" "video/quicktime"
    "video/x-msvideo" "video/mpeg" "video/ogg" "video/x-flv"
    "video/3gpp" "video/x-ms-wmv" "video/x-m4v" "video/mp2t"
    "application/x-matroska"
  ];
  audioTypes = [
    "audio/mpeg" "audio/flac" "audio/x-flac" "audio/ogg" "audio/x-wav"
    "audio/mp4" "audio/aac" "audio/opus" "audio/x-opus+ogg" "audio/webm"
  ];
  imageTypes = [
    "image/png" "image/jpeg" "image/gif" "image/webp" "image/bmp"
    "image/svg+xml" "image/avif" "image/tiff"
  ];
  archiveTypes = [
    "application/zip" "application/x-tar" "application/gzip"
    "application/x-7z-compressed" "application/vnd.rar"
    "application/x-xz" "application/zstd"
  ];
  webTypes = [
    "text/html" "application/xhtml+xml"
    "x-scheme-handler/about" "x-scheme-handler/unknown"
  ];
  linkTypes = [ "x-scheme-handler/http" "x-scheme-handler/https" ];
  textTypes = [
    "text/plain" "text/markdown" "application/json"
    "text/x-shellscript" "text/x-nix"
  ];
in
{
  # Main browser. Set in home.nix; defaults to Firefox. To switch, e.g.:
  #   custom.browser = {
  #     command = "${pkgs.chromium}/bin/chromium";
  #     desktopFile = "chromium-browser.desktop";
  #     windowClass = "chromium";
  #   };
  # URL prefixes the link router rewrites before opening (e.g. Construct 2
  # preview links to its proxy, modules/construct2/construct2.nix).
  options.custom.linkRouter.rewrites = lib.mkOption {
    type = lib.types.listOf (lib.types.submodule {
      options = {
        from = lib.mkOption { type = lib.types.str; };
        to = lib.mkOption { type = lib.types.str; };
      };
    });
    default = [ ];
    description = "Prefix rewrites applied to links before they are opened.";
  };

  options.custom.browser = {
    command = lib.mkOption {
      type = lib.types.str;
      default = "${config.programs.firefox.finalPackage}/bin/firefox";
      description = "Command that opens a URL in the main browser.";
    };
    desktopFile = lib.mkOption {
      type = lib.types.str;
      default = "firefox.desktop";
      description = "Desktop entry of the main browser (default for HTML files, Alt+F1).";
    };
    windowClass = lib.mkOption {
      type = lib.types.str;
      default = "firefox";
      description = "Regex matched (case-insensitive) against the browser's window class, used to raise it after opening a link.";
    };
    icon = lib.mkOption {
      type = lib.types.str;
      default = "firefox";
      description = "Icon for the link-router entry.";
    };
  };

  config = {
  # Replace the hand-made ~/.config/mimeapps.list (it lacked the GitHub
  # Desktop sign-in handler) instead of failing on the existing file.
  xdg.configFile."mimeapps.list".force = true;

  xdg.desktopEntries.link-router = {
    name = "Browser (link router)";
    exec = "${linkRouter} %U";
    icon = browser.icon;
    noDisplay = true;
    mimeType = linkTypes;
  };

  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      assign "mpv.desktop" (videoTypes ++ audioTypes)
      // assign "org.kde.gwenview.desktop" imageTypes
      // assign "org.kde.ark.desktop" archiveTypes
      // assign browser.desktopFile webTypes
      // assign "link-router.desktop" linkTypes
      // assign "org.kde.kate.desktop" textTypes
      // {
        "application/pdf" = "org.kde.okular.desktop";
        "inode/directory" = "org.kde.dolphin.desktop";

        # GitHub Desktop sign-in
        "x-scheme-handler/x-github-desktop-auth" = "github-desktop.desktop";
        "x-scheme-handler/x-github-desktop-dev-auth" = "github-desktop.desktop";
        "x-scheme-handler/x-github-client" = "github-desktop.desktop";
      };
  };
  };
}
