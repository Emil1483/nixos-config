{
  description = "NixOS configurations for all my machines";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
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
