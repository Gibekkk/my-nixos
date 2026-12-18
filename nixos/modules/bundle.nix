{
  imports = [
    ./filesystem.nix
    ./guest-home.nix # guest home-manager, re-applied every boot
    ./appimage.nix
    ./sshmode.nix
    ./mariadb.nix
    #./dconf.nix
    ./ssh.nix # authorized keys
    ./virtualbox.nix
    ./bootloader.nix
    ./sound.nix
    ./avahi.nix
    #./zram.nix
    ./env.nix
    ./user.nix
    #./xserver.nix
    ./nm.nix
    ./virtmanager.nix
    ./trim.nix
    ./thermald.nix
    ./bluetooth.nix
    ./tailscale.nix
    ./neovim.nix
    ./xdg.nix
    ./plasma.nix
    ./login-screen.nix # SDDM background, follows the Nixpaper wallpaper
    ./scripts.nix
    ./rdp.nix
    ./ftp.nix # FTP server, exposure follows sshmode
    ./graphics.nix
    ./flatpak.nix
    ./steam.nix
    ./nix-ld.nix
  ];
}
