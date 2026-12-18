# Lock screen behaviour. Its picture is the desktop template's first frame: desktop-template
# (wms/switcher) writes it to kscreenlockerrc whenever a template is applied, so it isn't set
# here (plasma-manager would put it back at every `hms`).
# Also imported by home-manager/guest.nix.
{ ... }: {
  programs.plasma.configFile = {
    # lock immediately, no grace period after the screen locks
    kscreenlockerrc.Daemon.LockGrace = 0;
  };
}
