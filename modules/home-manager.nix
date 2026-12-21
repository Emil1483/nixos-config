# home-manager, run as part of nixos-rebuild. Per-user config lives in home/<user>.nix.
{ inputs, ... }:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs; };
    # If a file home-manager wants to manage already exists, move it aside
    # as <name>.hm-bak instead of failing the rebuild.
    backupFileExtension = "hm-bak";
    users."e" = import ../home/e.nix;
  };
}
