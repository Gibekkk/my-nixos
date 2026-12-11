{ config, lib, pkgs, ... }:
let
  flakeDir = "${config.home.homeDirectory}/../shared/nix";
in {
  programs.fish = {
    enable = true;
    shellAliases = {
      rb    = "sudo nixos-rebuild switch --flake ${flakeDir}";
      hms   = "home-manager switch --flake ${flakeDir}";
      upd   = "nix flake update --flake ${flakeDir}";
      conf  = "nvim ${flakeDir}/nixos/configuration.nix";
      ff    = "fastfetch";
      sclean = "sudo nix-collect-garbage -d";
      hclean = "nix-env -p ~/.local/state/nix/profiles/home-manager --delete-generations old";
      clean = "sclean && hclean";
      fnix  = "cd ~/../shared/nix";
      diseth = "nmcli connection modify 'Wired connection 1' ipv4.never-default yes ipv6.never-default yes";
      eneth = "nmcli connection modify 'Wired connection 1' ipv4.never-default no ipv6.never-default no";
      reseth = "nmcli connection up 'Wired connection 1'";
      cls = "clear && fish_greeting";
    };
    functions.fish_greeting = ''
      echo "Welcome back, $USER" | lolcat
    '';
    plugins = [
      { name = "autopair"; src = pkgs.fishPlugins.autopair.src; }
    ];

    # Custom keybinds. mkAfter runs after fzf's own bindings.
    interactiveShellInit = lib.mkAfter ''
      bind --erase \ct \cr \ec
      bind \cf fzf-file-widget      # Ctrl+F: files
      bind \cr fzf-history-widget   # Ctrl+R: history
      bind \ct fzf-cd-widget        # Ctrl+T: cd
    '';
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
    defaultCommand = "fd --type f --hidden --exclude .git";
    fileWidgetCommand = "fd --type f --hidden --exclude .git";
    fileWidgetOptions = [ "--preview 'bat --color=always --line-range :200 {}'" ];
    changeDirWidgetCommand = "fd --type d --hidden --exclude .git";
  };

  programs.starship.enable = true;
  home.packages = with pkgs; [ fd bat ];
}
