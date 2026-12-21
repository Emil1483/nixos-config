# home-manager config for user "e".
{ config, pkgs, lib, inputs, ... }:

let
  # Live links into this repo (not copies in the Nix store), so edits to
  # dotfiles/ take effect immediately, without a rebuild. Assumes the repo
  # is checked out at ~/nixos-config.
  dotfiles = "${config.home.homeDirectory}/nixos-config/dotfiles";
  link = path: config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${path}";

  # Files generated for the current theme by theme-set.sh (git-ignored).
  themed = file: link "omarchy/current/${file}";
in
{
  home.username = "e";
  home.homeDirectory = "/home/e";

  xdg.configFile = {
    "hypr".source = link "hypr"; # Hyprland: hyprland.lua, bindings.lua, scripts/
    # Top bar. The whole folder is linked, so changes made in Wayle's settings
    # window (written to runtime.toml) also land in the repo.
    "wayle".source = link "wayle";
    "omarchy".source = link "omarchy"; # themes/, templates/, current/

    # Theme-dependent app configs: switch along with the theme.
    "wofi/config".source = link "wofi/config";
    "wofi/style.css".source = themed "wofi.css";
    "terminator/config".source = themed "terminator.config";
    "btop/themes/current.theme".source = themed "btop.theme";
    # Light/dark GTK3 theme follows the theme (replaces the file the gtk
    # module below would write; cursor settings are carried over).
    "gtk-3.0/settings.ini".source = lib.mkForce (themed "gtk3-settings.ini");
  };

  # Wallpapers that ship with Omarchy's themes (pinned flake input), read by
  # background.sh next to the repo's own themes/<name>/backgrounds/.
  xdg.dataFile."omarchy/themes".source = "${inputs.omarchy}/themes";

  # Generate the theme files on first activation, so apps find them before
  # Hyprland's first start. Later theme changes go through the theme menu.
  home.activation.omarchyTheme = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [ ! -e "${dotfiles}/omarchy/current/name" ]; then
      run ${pkgs.bash}/bin/bash "${dotfiles}/hypr/scripts/theme-set.sh" --no-reload
    fi
  '';

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "current"; # btop/themes/current.theme, from the theme
      theme_background = false;
      vim_keys = true;
    };
  };

  # GTK theme (Adwaita / Adwaita-dark). Which one is picked follows the
  # theme: theme-set.sh writes gtk-3.0/settings.ini and the dconf keys.
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };
  # Light/dark preference (color-scheme, read by Chrome through the desktop
  # portal) follows the theme: theme-set.sh writes it on every theme change.

  # Normal arrow cursor everywhere (instead of Hyprland's fallback cursor).
  home.pointerCursor = {
    enable = true;
    name = "Adwaita";
    package = pkgs.adwaita-icon-theme;
    size = 24;
    gtk.enable = true;
    hyprcursor.enable = true;
  };

  # The home-manager release this config was first written for. Like
  # system.stateVersion, don't change it casually.
  home.stateVersion = "26.11";
}
