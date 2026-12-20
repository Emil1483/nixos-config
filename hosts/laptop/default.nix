{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # The NixOS release first installed on THIS machine. Never change it
  # casually; each host keeps its own value.
  system.stateVersion = "26.11";
}
