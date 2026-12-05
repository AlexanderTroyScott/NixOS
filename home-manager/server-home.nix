# Shared home-manager profile for headless servers (coral, prism).
# Each host's home.nix sets home.username/homeDirectory and imports this.
{
  config,
  pkgs,
  ...
}: let
  repoDir = "${config.home.homeDirectory}/Github/NixOS";
  nixos-push = pkgs.writeShellScriptBin "nixos-push" ''
    set -euo pipefail
    cd "${repoDir}"
    if [[ -n "$(git status --porcelain)" ]]; then
      git add -A
      git commit -m "sync from $(hostname): $(date '+%Y-%m-%d %H:%M')"
      echo "Committed local changes."
    fi
    if ! git pull --rebase --autostash; then
      echo "nixos-push: git pull failed — resolve conflicts ('git status')," >&2
      echo "then 'git rebase --continue' and run nixos-push again." >&2
      exit 1
    fi
    git push
    echo "Pushed to origin."
  '';
in {
  nixpkgs.config.allowUnfree = true;

  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    settings = {
      user.name = "AlexanderTroyScott";
      user.email = "Alexander.Troy.Scott@gmail.com";

      # Pulls are rebased (no merge bubbles) and uncommitted work is
      # auto-stashed, so a plain `git pull` is always safe to run.
      pull.rebase = true;
      rebase.autoStash = true;
      fetch.prune = true;

      # Send all GitHub traffic over SSH so pushes authenticate with the
      # device key even when a remote URL is HTTPS.
      url."git@github.com:".insteadOf = "https://github.com/";
    };
  };

  # One-time per device: generate the key and add the public half to your
  # GitHub account (see README.md, "Setting up a new device").
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings."github.com" = {
      User = "git";
      IdentityFile = "~/.ssh/id_ed25519";
      IdentitiesOnly = true;
    };
  };

  # Commit + pull + push in one command; see README.md.
  home.packages = [nixos-push];
}
