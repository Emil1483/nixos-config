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
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.caskaydia-mono # top bar font and icons
  ];

  # Used by the top bar (Wayle): battery, power profile and Bluetooth menus.
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  hardware.bluetooth.enable = true;

  # Run Electron/Chromium apps (VS Code, Chrome) natively on Wayland.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    wofi # launcher and menus (SUPER+SPACE, SUPER+K, ...)
    nautilus # file manager (SUPER+SHIFT+F)
    wayle # top bar with Wi-Fi/Bluetooth/sound/battery menus, notifications, OSD
    swaybg # background (set by the theme, see background.sh)
    hyprlock # lock screen
    hypridle # idle daemon
    hyprpolkitagent # polkit auth prompts
    wl-clipboard
    grim # screenshots
    slurp # region selection for screenshots
    brightnessctl

    # Used by the Omarchy-style keybindings in ~/.config/hypr
    jq # keybindings menu (SUPER+K), screenshots
    libnotify # notify-send
    playerctl # media keys
    cliphist # clipboard history (SUPER+CTRL+V)
    wofi-emoji # emoji picker (SUPER+CTRL+E)
    hyprpicker # color picker (SUPER+PRINT)
    hyprsunset # nightlight (SUPER+CTRL+N)
    wf-recorder # screen recording (ALT+PRINT)
    btop # activity monitor (SUPER+SHIFT+T)
    imagemagick # theme picker previews (theme-preview.sh)
  ];
}
