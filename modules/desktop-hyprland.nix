# Hyprland (Wayland compositor) desktop.
{ config, pkgs, ... }:

{
  programs.hyprland.enable = true;

  # Login screen: greetd + tuigreet, offering the installed Wayland sessions.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
      user = "greeter";
    };
  };

  # Things GNOME used to provide implicitly.
  services.gnome.gnome-keyring.enable = true; # secrets for Chrome/VS Code
  security.pam.services.greetd.enableGnomeKeyring = true;
  services.gvfs.enable = true; # trash, mounting in file managers
  services.udisks2.enable = true;
  programs.dconf.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ]; # file pickers
  fonts.packages = with pkgs; [ noto-fonts noto-fonts-color-emoji nerd-fonts.jetbrains-mono ];

  # Run Electron/Chromium apps (VS Code, Chrome) natively on Wayland.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    kitty # terminal used by Hyprland's default config (SUPER+Q)
    wofi # launcher used by the default config (SUPER+R)
    nautilus # file manager (SUPER+E once configured)
    waybar # status bar
    mako # notifications
    hyprpaper # wallpaper
    hyprlock # lock screen
    hypridle # idle daemon
    hyprpolkitagent # polkit auth prompts
    wl-clipboard
    grim # screenshots
    slurp # region selection for screenshots
    brightnessctl
    pavucontrol
    networkmanagerapplet
  ];
}
