# GRUB (EFI) bootloader with the Minecraft-style minegrub theme.
# https://github.com/Lxtharia/minegrub-theme
{ inputs, ... }:

{
  imports = [
    inputs.minegrub-theme.nixosModules.default
  ];

  boot.loader.efi.canTouchEfiVariables = true;

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev"; # EFI only, don't write to an MBR

    # Detect Windows (and any other OSes) automatically at rebuild time.
    useOSProber = true;

    minegrub-theme = {
      enable = true;
      splash = "100% Flakes!";
      background = "background_options/1.8  - [Classic Minecraft].png";
      # Entries in the menu: "NixOS", "NixOS - All configurations", Windows (os-prober),
      # "UEFI Firmware Settings". Change this if the bottom bar overlaps the buttons.
      boot-options-count = 4;
    };
  };
}
