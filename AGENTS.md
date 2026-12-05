# AGENTS.md

## Repo type

NixOS flake-based system configuration for three hosts:

- **zenbook** — ASUS Zenbook laptop, user `alex` (primary desktop)
- **coral** — headless/server host, user `actuary`
- **prism** — headless/server host (like coral), user `alex` (scaffolded; hardware config is a placeholder)

User-facing setup docs (SSH key bootstrap, git workflow) live in `README.md`.

## Commands

```bash
# Build and activate (requires sudo)
sudo nixos-rebuild switch --flake .#zenbook
sudo nixos-rebuild switch --flake .#coral
sudo nixos-rebuild switch --flake .#prism

# Dry-build without switching
sudo nixos-rebuild build --flake .#zenbook

# Update all flake inputs
nix flake update

# Bump the Eye of Zomm app pin to its latest upstream release
nix run .#update-eoz

# Format all .nix files (uses alejandra)
nix fmt

# Validate flake
nix flake check
```

There are no tests, lint, or typecheck commands. `nix flake check` and a successful `nixos-rebuild build` are the only verification steps.

## Architecture

Entry point: `flake.nix` — single `nixosConfigurations` output with three hosts.

**Two-layer structure:**
- `nixos/` — system-level config (root, whole system)
- `home-manager/` — user-level config (dotfiles, user packages, desktop apps)

**Server hosts (coral, prism) share code:**
- `nixos/server/common.nix` — shared headless profile (nix plumbing, Docker, SSH, runners, NFS). Imported by each server host's `configuration.nix`.
- `modules/nixos/server.nix` — `my.server.*` options (`user`, `runners`, `nfsMounts`); per-host differences are data set in `nixos/hosts/<name>/configuration.nix`.
- `home-manager/server-home.nix` — shared server home profile (git identity, GitHub SSH, `nixos-push` helper); imported by each server host's `home.nix`.

### Key wiring

- Flake inputs are passed to all modules via `specialArgs = {inherit inputs outputs;}`.
- Overlays from `overlays/default.nix` are applied in each host's `configuration.nix` (not in flake.nix).
- Home-manager is embedded as a NixOS module (not standalone). Config lives in `home-manager/home.nix` and is wired per-host in `flake.nix`.
- `home-manager.backupFileExtension = "backup"` is set in `nixos/configuration.nix` — existing dotfiles get `.backup` suffix on conflict.

### Overlay pattern

Three overlays defined in `overlays/default.nix`:
- `additions` — custom packages from `pkgs/` (currently `eye-of-zomm` and its `update-eoz` updater)
- `modifications` — patched upstream packages (pcloud override)
- `unstable-packages` — exposes nixpkgs-unstable as `pkgs.unstable.*`

To use an unstable package anywhere: `pkgs.unstable.packageName`.

### Stylix theming

Theming is centralized via Stylix in `nixos/desktop.nix`. Uses Dracula base16 scheme. Stylix auto-themes many apps. Custom wallpaper is fetched via `pkgs.fetchurl` — the sha256 comment in that file documents how to regenerate the hash.

### Display management

Monitor configuration lives in `home-manager/hypr/monitors.nix` as static Hyprland monitor rules (generated into `monitors.lua`, loaded from `hyprland.lua`). Kanshi is disabled (`services.kanshi.enable = false` in `home-manager/home.nix`). When editing display settings, edit the monitor rules in `home-manager/hypr/monitors.nix`.

## File map

### nixos/ (system)

| File | Purpose |
|------|---------|
| `configuration.nix` | Core: users, networking, Docker, SSH, nix settings, overlay application |
| `desktop.nix` | Hyprland WM, SDDM, Stylix config, system desktop packages |
| `building.nix` | Remote builder config (not imported by default — check if needed) |
| `hardware/storage.nix` | NFS mounts to Unraid server |
| `hardware/printer.nix` | Canon printer via CUPS |
| `configs/fonts.nix` | System fonts |
| `configs/wireguard.nix` | WireGuard firewall rules |
| `hosts/coral/` | Coral host: `my.server.*` values (runners, NFS mounts), Plex (commented out) |
| `hosts/prism/` | Prism host: scaffolded from coral — placeholder hardware config, TODOs for runner labels/mounts |
| `server/common.nix` | Shared headless-server profile used by coral and prism |

### home-manager/ (user: alex)

| File | Purpose |
|------|---------|
| `home.nix` | User packages, session vars, git config — imports everything else |
| `server-home.nix` | Shared headless-server home profile (coral/prism): git identity, GitHub SSH, `nixos-push` helper |
| `hypr/hyprland.nix` | Keybindings, window rules, animations, autostart |
| `hypr/hyprpanel.nix` | Bar config |
| `hypr/hyprlock.nix` | Lock screen |
| `hypr/hypridle.nix` | Idle timeouts (5min lock → 5.5min DPMS → 30min suspend); launched from the autostart block in `hypr/hyprland.nix` |
| `hypr/hyprpaper.nix` | Wallpaper (hyprpaper runs as the `hyprpaper.service` systemd user service created by Stylix's hyprpaper target — do not also autostart it) |
| `hypr/monitors.nix` | Monitor rules (LG 4Ks when docked, eDP-1 undocked) + ASUS keyboard backlight bindings |
| `vscode.nix` | VS Code extensions and settings |
| `kitty.nix` | Terminal config |
| `fuzzel.nix` | App launcher |
| `theme/icons.nix` | Icon theme |

### overlays/ and pkgs/

`overlays/default.nix` — three overlays (see above). `pkgs/default.nix` — custom packages entry point. `pkgs/eye-of-zomm/` — Eye of Zomm (EQLWiki) app for EverQuest Legends, packaged from the upstream AppImage release; `update.nix` is the `update-eoz` script that bumps the package's version/hash pin to the latest upstream release.

### modules/

`modules/nixos/server.nix` — reusable `my.server.*` options for headless servers (wired through `modules/nixos/default.nix`). `modules/home-manager/default.nix` — empty placeholder.

## Gotchas

- `nixos/hardware/zenbook/hardware-configuration.nix` is auto-generated by `nixos-generate-config`. Don't edit it manually; regenerate if hardware changes.
- `nixos/building.nix` defines a remote builder but is **not imported** in any configuration by default. It's a reference/template.
- The `coral` and `prism` hosts do not import Stylix, Hyprland, or desktop modules — they're headless servers.
- Coral/prism use `home-manager` with per-host `home.nix` files (`nixos/hosts/<name>/home.nix`) importing `home-manager/server-home.nix`, not `home-manager/home.nix`.
- `modules/home-manager/` is an empty placeholder.
- `nixos/hosts/prism/hardware-configuration.nix` contains **fake placeholder UUIDs** — regenerate on the device before building prism for real.
- `nixos/building.nix` has a pre-existing syntax error (it is a template fragment, not a module), so `nix fmt` reports a parse failure on it. Ignore or fix separately; it is not imported anywhere.
- The `zen-browser` flake input is commented out in the `outputs` destructuring but still passed via `inputs` — it's accessed as `inputs.zen-browser.packages` in `desktop.nix`.
- Flake inputs use `nixpkgs` (unstable) as the base. There is no stable nixpkgs input.
- `nix.gc` is configured for weekly garbage collection, deleting generations older than 7 days.
