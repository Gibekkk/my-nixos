{ inputs, ... }: {
  # Linstruct (github:Gibekkk/linstruct): native Linux editor for Construct 2
  # projects (.capx / .caproj), with a menu entry and file associations.
  imports = [ inputs.linstruct.homeManagerModules.default ];

  programs.linstruct = {
    enable = true;

    # Copy Construct 2's runtime into ~/.local/share/linstruct (done when Linstruct
    # starts, and again when this folder changes). If the folder is gone, the copy stays.
    c2ImportFrom = "/home/gibekkk/Documents/Projects/Construct/game-archives/Construct 2";

    projectsDir = "/home/gibekkk/Documents/Projects/Construct/game-archives";
    exportDir= "/home/gibekkk/Documents/Projects/Construct";
    theme = "catppuccin-frappe";
  };
}
