{
  description = "Gibekkk's NixOS";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    nur ={
     url = "git+https://github.com/nix-community/NUR";
     inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    nix-flatpak = {
      url = "github:gmodena/nix-flatpak";
    };

    zapfast = {
      url = "github:crmne/zapfast";
    };

    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
    
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # native Linux editor for Construct 2 projects (home-manager/modules/linstruct.nix)
    linstruct = {
      url = "github:Gibekkk/linstruct";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # live wallpaper picker: wallpaper, clock preset, lock + login screen
    # (home-manager/modules/wms/nixpaper.nix, nixos/modules/login-screen.nix)
    nixpaper = {
      url = "github:Gibekkk/nixpaper";
      inputs.nixpkgs.follows = "nixpkgs";
    };
};

  outputs = { self, nixpkgs, nixpkgs-unstable, home-manager, nix-flatpak, disko, nur, ... }@inputs:

    let
      system = "x86_64-linux";
     in {

    # Gibekkk - system hostname
    nixosConfigurations.Gibekkk = nixpkgs.lib.nixosSystem {
      specialArgs = {
        pkgs-unstable = import nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        };
        inherit inputs system;
      };
      modules = [
        nix-flatpak.nixosModules.nix-flatpak
        ./nixos/configuration.nix
        nur.modules.nixos.default
        # only for the guest (nixos/modules/guest-home.nix); gibekkk stays standalone below
        home-manager.nixosModules.home-manager
      ];
    };

    # gibekkk - username
    homeConfigurations.gibekkk = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.${system};
      extraSpecialArgs = {
        pkgs-unstable = import nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
        };
        inherit inputs system;
      };
      modules = [
      inputs.plasma-manager.homeModules.plasma-manager
      nix-flatpak.homeManagerModules.nix-flatpak
      ./home-manager/home.nix
      nur.modules.homeManager.default
      ];
    };

    # gibets (guest) has no standalone config: its home is tmpfs and is rebuilt
    # at every boot by the NixOS module in nixos/modules/guest-home.nix.
  };
}
