# Hyprland (Wayland compositor) desktop.
{ config, lib, pkgs, ... }:

{
  programs.hyprland.enable = true;

  # Login: at boot greetd logs "e" straight into Hyprland (initial_session),
  # and hyprland.lua starts hyprlock right away (HYPRLOCK_AT_START), so the
  # boot password prompt is the themed lock screen. After logging out,
  # tuigreet (default_session) is shown instead.
  services.greetd = {
    enable = true;
    settings.initial_session = {
      command = "env HYPRLOCK_AT_START=1 ${config.programs.hyprland.package}/bin/start-hyprland";
      user = "e";
    };
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --remember-session --sessions ${config.services.displayManager.sessionData.desktops}/share/wayland-sessions";
      user = "greeter";
    };
  };

  # Things GNOME used to provide implicitly.
  services.gnome.gnome-keyring.enable = true; # secrets for Chrome/VS Code
  security.pam.services.greetd.enableGnomeKeyring = true;

  # Lock screen. Also installs its PAM service; without one hyprlock can't
  # check passwords at all.
  programs.hyprlock.enable = true;
  # With autologin no password reaches PAM at login, so the login keyring
  # starts locked; typing the password into hyprlock unlocks it, so Chrome and
  # VS Code never ask for it. Needs keyring password = login password.
  security.pam.services.hyprlock.enableGnomeKeyring = true;
  # Per-host hyprlock additions, sourced at the end of dotfiles/hypr/hyprlock.conf
  # (that folder is shared by all hosts). Hosts override it, e.g. the laptop's
  # fingerprint auth in hosts/laptop/fingerprint.
  home-manager.users."e".xdg.configFile."hypr-host/hyprlock.conf".text =
    lib.mkDefault "# No per-host hyprlock settings on this host.\n";

  services.gvfs.enable = true; # trash, mounting in file managers
  services.udisks2.enable = true;
  programs.dconf.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ]; # file pickers
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.jetbrains-mono
    nerd-fonts.caskaydia-mono # top bar font and icons
    fira-code
  ];

  # Used by the top bar (Wayle): battery, power profile and Bluetooth menus.
  services.upower.enable = true;
  services.power-profiles-daemon.enable = true;
  hardware.bluetooth.enable = true;

  # Run Electron/Chromium apps (VS Code, Chrome) natively on Wayland.
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  environment.systemPackages = with pkgs; [
    # launcher and menus (SUPER+SPACE, SUPER+K, ...), with emoji picker (SUPER+CTRL+E)
    (rofi.override { plugins = [ rofi-emoji ]; })
    nautilus # file manager (SUPER+SHIFT+F)
    wayle # top bar with Wi-Fi/Bluetooth/sound/battery menus, notifications, OSD
    swaybg # background (set by the theme, see background.sh)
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
    hyprpicker # color picker (SUPER+PRINT)
    hyprsunset # nightlight (SUPER+CTRL+N)
    wf-recorder # screen recording (ALT+PRINT)
    btop # activity monitor (SUPER+SHIFT+T)
    imagemagick # theme picker cards and decks (theme-preview.sh, theme-menu.sh)
    imv # theme picker viewer (theme-menu.sh)
  ];
}
