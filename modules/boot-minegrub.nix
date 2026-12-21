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

    # Windows Boot Manager lives on the same ESP (nvme0n1p1, UUID 4004-F537).
    # Chainload it explicitly instead of relying on os-prober.
    extraEntries = ''
      menuentry "Windows" --class windows {
        insmod part_gpt
        insmod fat
        insmod chain
        search --no-floppy --fs-uuid --set=root 4004-F537
        chainloader /EFI/Microsoft/Boot/bootmgfw.efi
      }
    '';

    minegrub-theme = {
      enable = true;
      splash = "100% Flakes!";
      background = "background_options/1.8  - [Classic Minecraft].png";
      # Entries in the menu: "NixOS", "NixOS - All configurations", "Windows",
      # "UEFI Firmware Settings". Change this if the bottom bar overlaps the buttons.
      boot-options-count = 4;
    };
  };
}
