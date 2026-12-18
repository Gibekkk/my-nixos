# Lock screen behaviour. Its picture is the wallpaper's still: Nixpaper (../nixpaper.nix) writes it
# to kscreenlockerrc whenever a wallpaper is applied, so it isn't set here (plasma-manager would put
# it back at every `hms`).
# Also imported by home-manager/guest.nix.
{ ... }: {
  programs.plasma.configFile = {
    # lock immediately, no grace period after the screen locks
    kscreenlockerrc.Daemon.LockGrace = 0;
  };
}
