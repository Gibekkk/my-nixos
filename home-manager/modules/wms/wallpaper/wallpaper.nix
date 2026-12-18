# Video wallpaper plugin (Smart Video Wallpaper Reborn), installed for Plasma.
# Which video plays, its settings, and when the still image is used instead
# (custom.desktop.wallpaperMode) come from the desktop template and are applied by
# desktop-template (wms/switcher), so nothing here depends on a wallpaper.
{ pkgs, ... }:

let
  pluginId = "luisbocanegra.smart.video.wallpaper.reborn";

  # Same approach as the widgets: fetch the plugin and install its QML package
  svwr = pkgs.stdenvNoCC.mkDerivation {
    pname = "smart-video-wallpaper-reborn";
    version = "git-0b4beb8";
    src = pkgs.fetchFromGitHub {
      owner = "luisbocanegra";
      repo = "plasma-smart-video-wallpaper-reborn";
      rev = "0b4beb873850d5a857fe35af9d63571d9df35e63";
      hash = "sha256-mKDU/CU7BaqyBQpjvFsV20kWKh/b89gIgha8HVh8/OA=";
    };

    # Don't let windows that are demanding attention (and not focused) count
    # toward pausing the video
    postPatch = ''
      substituteInPlace package/contents/ui/TasksModel.qml \
        --replace-fail 'if (filterByActive && !tasksModel.data(currentTask, isActive))' \
'if (tasksModel.data(currentTask, abstractTasksModel.IsDemandingAttention) && !tasksModel.data(currentTask, isActive))
                continue;

            if (filterByActive && !tasksModel.data(currentTask, isActive))'
    '';

    dontBuild = true;
    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/plasma/wallpapers/${pluginId}
      cp -r package/metadata.json package/contents $out/share/plasma/wallpapers/${pluginId}/
      runHook postInstall
    '';
  };

in
{
  xdg.dataFile."plasma/wallpapers/${pluginId}".source =
    "${svwr}/share/plasma/wallpapers/${pluginId}";
}
