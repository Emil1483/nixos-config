# nixos-config

NixOS flake for all my machines.

```
flake.nix               # entry point; lists every host
modules/common.nix      # shared by all hosts
modules/*.nix           # optional shared modules (imported from common or a host)
hosts/<name>/           # per-machine config + hardware-configuration.nix
```

## Apply

```sh
sudo nixos-rebuild switch --flake ~/nixos-config#laptop
```

(Once the hostname matches the host name, `sudo nixos-rebuild switch --flake ~/nixos-config` is enough.)

Note: flakes only see files tracked by git — `git add` new files before rebuilding.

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
