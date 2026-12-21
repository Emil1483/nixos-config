{
  description = "NixOS configurations for all my machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Omarchy v4.5.0: the last release that keeps theme wallpapers in git.
    # Only its themes/*/backgrounds are used (see home/e.nix).
    omarchy = {
      url = "github:omacom/omarchy/v4.5.0";
      flake = false;
    };
    minegrub-theme = {
      url = "github:Lxtharia/minegrub-theme";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, ... }@inputs:
    let
      mkHost = hostName: system: nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = { inherit inputs; };
        modules = [
          ./modules/common.nix
          ./hosts/${hostName}
          { networking.hostName = hostName; }
        ];
      };
    in
    {
      nixosConfigurations = {
        laptop = mkHost "laptop" "x86_64-linux";
        # desktop = mkHost "desktop" "x86_64-linux";
      };
    };
}
