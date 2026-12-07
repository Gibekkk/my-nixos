{ pkgs, inputs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ./packages.nix
    ./modules/bundle.nix
  ];

  networking.hostName = "Gibekkk"; # Define your hostname.
 
  networking.extraHosts = ''
    100.105.193.52 bobian
    100.116.34.120 rudos
    100.84.145.118 syariati
  '';

  time.timeZone = "Asia/Makassar"; # Set your time zone.

  i18n.defaultLocale = "en_US.UTF-8"; # Select internationalisation properties.

  nix.settings.experimental-features = [ "nix-command" "flakes" ]; # Enabling flakes

  # Weekly: delete system generations older than 14 days and collect garbage
  # (the boot menu keeps the last 10 anyway, see bootloader.nix)
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  system.stateVersion = "26.05"; # Don't change it bro
}
