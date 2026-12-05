# NixOS Configuration

Single flake for all my NixOS hosts.

```bash
sudo nixos-rebuild switch --flake .#zenbook   # laptop
sudo nixos-rebuild switch --flake .#coral     # headless server
sudo nixos-rebuild switch --flake .#prism     # headless server
```

| Host | Role | User |
|------|------|------|
| `zenbook` | Laptop (Hyprland desktop) | `alex` |
| `coral` | Headless server (Docker, GitHub runners) | `actuary` |
| `prism` | Headless server, same role as coral | `alex` |

---

## Setting up a new device (one-time)

### 1. GitHub SSH key (push without ever authenticating again)

Generate a device key and add the **public** half to your GitHub account:

```bash
ssh-keygen -t ed25519 -C "$(hostname)" -f ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub
```

Copy the output → [github.com → Settings → SSH and GPG keys → New SSH key](https://github.com/settings/ssh/new).
Test with `ssh -T git@github.com`.

The private key never leaves the device and never goes in this repo; the
config (`home-manager/server-home.nix`) just points git/ssh at
`~/.ssh/id_ed25519`. All GitHub traffic is forced over SSH, so pushes
work even for HTTPS remote URLs.

### 2. Clone and build

```bash
mkdir -p ~/Github && cd ~/Github
git clone git@github.com:AlexanderTroyScott/NixOS.git
cd NixOS
sudo nixos-rebuild switch --flake .#<hostname>
```

### 3. Servers only: runner tokens and hardware config

- Create the GitHub runner PAT files referenced in the host's
  `configuration.nix` (e.g. `echo -n "TOKEN" | sudo tee /etc/nixos/alex.token && sudo chmod 600 /etc/nixos/alex.token`).
  Use fine-grained PATs with "Read and Write access to self hosted runners".
- If the host was scaffolded (like `prism` was), regenerate its
  `hardware-configuration.nix` on the device first:
  `sudo nixos-generate-config --show-hardware-config > nixos/hosts/<host>/hardware-configuration.nix`
- Set a real password: `passwd` (the config only sets an initial
  bootstrap password for fresh accounts).

## Daily workflow on servers

- **Before making changes:** `git pull` — always safe (pulls rebase and
  auto-stash uncommitted work, see `home-manager/server-home.nix`).
- **When done:** `nixos-push` — one command that commits whatever is on
  the device with an auto-generated message, rebases on top of origin,
  and pushes. If a rebase conflicts it stops and tells you what to do;
  nothing is overwritten.

## Layout

- `flake.nix` — inputs and the per-host `nixosConfigurations` entries
- `nixos/` — system config. `server/common.nix` is the shared headless
  server profile; `hosts/<name>/` is per-host data (`my.server.*` options,
  hostname, hardware).
- `home-manager/` — user config. `home.nix` is the laptop;
  `server-home.nix` is the shared headless profile (git, ssh, `nixos-push`).
- `modules/nixos/server.nix` — `my.server.*` options (user, runners, NFS mounts)
- `overlays/`, `pkgs/` — custom packages (Eye of Zomm) and overlays
