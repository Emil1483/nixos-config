# nixos-config

NixOS flake for all my machines.

```
flake.nix               # entry point; lists every host
modules/common.nix      # shared by all hosts
modules/*.nix           # optional shared modules (imported from common or a host)
hosts/<name>/           # per-machine config + hardware-configuration.nix
home/<user>.nix         # home-manager config per user (applied by nixos-rebuild)
dotfiles/               # app configs, linked into ~/.config by home/e.nix
  hypr/                 #   Hyprland: hyprland.lua, bindings.lua (Omarchy keys), hypridle.conf, scripts/
  wayle/config.toml     #   top bar (Wayle): defaults + theme colors
```

`~/.config/hypr` and `~/.config/wayle/config.toml` are live links to `dotfiles/`, so edits
there apply immediately (Hyprland reloads on save) — no rebuild needed. Only
adding a _new_ linked folder to `home/e.nix` needs a rebuild. This assumes the
repo is checked out at `~/nixos-config`.

Press SUPER + K in Hyprland to see all keybindings.

## Themes (Omarchy-style)

SUPER + CTRL + SHIFT + SPACE picks a theme; SUPER + CTRL + SPACE cycles backgrounds.

- `dotfiles/omarchy/themes/<name>/colors` — a theme's palette. Copy a folder to add one.
- `dotfiles/omarchy/themes/<name>/backgrounds/` — drop wallpapers here (otherwise a solid color).
- `dotfiles/omarchy/templates/` — per-app files (bar colors, menus, Terminator,
  btop, window borders) with `{{color}}` placeholders. `theme-set.sh` renders them into
  `dotfiles/omarchy/current/` (git-ignored), which the app configs point at.

Terminator's config is generated too: change settings in the template, not in
Terminator's preferences dialog (those are overwritten on the next theme switch).

## Apply

```sh
sudo nixos-rebuild switch --flake ~/nixos-config#laptop
```

(Once the hostname matches the host name, `sudo nixos-rebuild switch --flake ~/nixos-config` is enough.)

Note: flakes only see files tracked by git — `git add` new files before rebuilding.

## Restore after a reinstall

1. Install NixOS from the ISO, creating user `e` (home must be `/home/e`).
2. Clone the repo to exactly `~/nixos-config` (the dotfile links in `home/e.nix` assume that path):
   ```sh
   nix-shell -p git
   git clone https://github.com/Emil1483/nixos-config.git ~/nixos-config
   ```
3. Copy in the new hardware config — the reinstall gives the partitions new UUIDs,
   so the committed one won't boot:
   ```sh
   cp /etc/nixos/hardware-configuration.nix ~/nixos-config/hosts/laptop/
   ```
4. Rebuild, then reboot:
   ```sh
   sudo nixos-rebuild switch --flake ~/nixos-config#laptop
   ```

## Update packages

```sh
nix flake update        # bumps flake.lock
sudo nixos-rebuild switch --flake ~/nixos-config
```

## Add a new host (e.g. desktop)

1. On the new machine: `nixos-generate-config --show-hardware-config > hosts/desktop/hardware-configuration.nix`
2. Create `hosts/desktop/default.nix` (copy laptop's, set `system.stateVersion` to that machine's install release).
3. Uncomment/add `desktop = mkHost "desktop" "x86_64-linux";` in `flake.nix`.
4. `git add -A && sudo nixos-rebuild switch --flake ~/nixos-config#desktop`
