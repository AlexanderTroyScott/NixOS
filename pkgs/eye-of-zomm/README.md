# Eye of Zomm (EQLWiki)

NixOS package for [Eye of Zomm](https://github.com/Maergoth/EQL-EOZ), a desktop
companion app for EverQuest Legends (game-log following, live maps, wiki loot,
combat parse, triggers, character sheets for EQLWiki).

Packaged from the upstream **AppImage** release with `appimageTools.wrapType2`.
The `version` and `hash` in `default.nix` are pinned; bump them with the
`update-eoz` script below rather than editing them by hand.

## Commands

```bash
# Build the app without installing
nix build .#eye-of-zomm

# Install / activate (requires sudo)
sudo nixos-rebuild switch --flake .#zenbook
sudo nixos-rebuild switch --flake .#coral

# Dry-build without switching
sudo nixos-rebuild build --flake .#zenbook

# Update the app to the latest upstream release
nix run .#update-eoz        # checks GitHub, rewrites version + hash in default.nix

# Then rebuild to install the new version
sudo nixos-rebuild switch --flake .#zenbook

# Format nix files
nix fmt
```

## What `nix run .#update-eoz` does

1. Asks the GitHub API for the latest release of `Maergoth/EQL-EOZ`.
2. If the pin is already current, stops ("nothing to do").
3. Otherwise downloads the release's `x64.AppImage`, computes its SRI hash,
   and rewrites `version` and `hash` in `pkgs/eye-of-zomm/default.nix`.
4. Prints the next steps (`nix fmt .` and a rebuild).

The build itself stays pure/reproducible — a rebuild never reaches out to the
network on its own; the updater is the explicit "check for a new version" step.

To test the updater without changing anything:

```bash
nix build .#update-eoz -o /tmp/update-eoz
/tmp/update-eoz/bin/update-eoz
```

## Notes

- **Speech triggers (TTS):** the app talks to speech-dispatcher. For speech to
  work, enable the daemon in your NixOS config:
  `services.speechd.enable = true;`
- The launcher keeps upstream's `--no-sandbox` Electron flag (as upstream's
  desktop entry does). The installed desktop file launches
  `eye-of-zomm %U` and registers the `eqleoz://` URL scheme.
- The app auto-updater inside the app won't replace the Nix-installed binary;
  use `nix run .#update-eoz` instead (the app will just reveal downloaded
  packages for manual install).
- Upstream notes X11/XWayland works best for the floating overlays; on native
  Wayland, panel placement and mouse passthrough depend on the compositor.
- Point the app at the real game directory inside your Wine/Proton prefix if
  applicable.

## Files

| File | Purpose |
|------|---------|
| `default.nix` | The package (AppImage wrap, desktop entry, icon) |
| `update.nix` | `update-eoz` — bumps the version/hash pin to the latest release |
