{
  imports = [
    ./autostart.nix
    ./default-apps.nix
    ./linstruct.nix
    ./cursor.nix
    ./git.nix
    ./htop.nix
    ./alacritty.nix
    ./zapfast.nix
    ./wms/plasma/plasma.nix
    ./wms/plasma/plasma-workspace.nix
    ./wms/plasma/plasma-panel.nix
    ./wms/desktop.nix   # wallpaper, lock screen, clock, templates + switcher (options in home.nix)
    ./vesktop.nix
    ./firefox.nix
    ./spicetify.nix
    ./dolphin.nix
    ./node.nix
    #./qt.nix

  ];
}
