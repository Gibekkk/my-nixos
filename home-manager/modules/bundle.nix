{
  imports = [
    ./autostart.nix
    ./default-apps.nix
    ./construct2/construct2.nix
    ./cursor.nix
    ./git.nix
    ./htop.nix
    ./alacritty.nix
    ./zapfast.nix
    ./wms/plasma/plasma.nix
    ./wms/plasma/plasma-workspace.nix
    ./wms/plasma/plasma-panel.nix
    ./wms/plasma/plasma-wallpaper.nix
    ./vesktop.nix
    ./firefox.nix
    ./spicetify.nix
    ./conky/conky.nix
    ./rainmeter/rainmeter.nix   # desktop clock widget; pick conky/rainmeter in home.nix
    ./dolphin.nix
    ./node.nix
    #./qt.nix

  ];
}
