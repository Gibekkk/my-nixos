# Desktop clock: the rainmeter Plasma widget or the conky overlay
# (custom.desktop.clock in home.nix, or the switcher popup when it is null).
# Its layout comes from the desktop template (wms/templates/*/template.nix, `clock`),
# and desktop-template (wms/switcher) places / starts whichever clock is chosen.
{
  imports = [
    ./rainmeter/rainmeter.nix
    ./conky/conky.nix
  ];
}
