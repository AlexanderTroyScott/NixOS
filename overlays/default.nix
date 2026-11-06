# This file defines overlays
{inputs, ...}: {
  # This one brings our custom packages from the 'pkgs' directory
  additions = final: _prev: import ../pkgs final;

  # This one contains whatever you want to overlay
  # You can change versions, add patches, set compilation flags, anything really.
  # https://nixos.wiki/wiki/Overlays
  modifications = final: prev: {
    # example = prev.example.overrideAttrs (oldAttrs: rec {
    # ...
    # });
    pcloud = prev.pcloud.overrideAttrs (oldAttrs: {
      meta = oldAttrs.meta // {free = true;};
      url = "github:NixOS/nixpkgs/release-21.11";
    });

    # opencode 2.2.5 ships one node_modules FOD hash for all platforms, but the
    # output differs per platform, so the build fails with a hash mismatch on
    # Linux. Backport of NixOS/nixpkgs#582675 (the correct Linux hash). Remove
    # this override once the pinned nixos-unstable includes commit c399e1b7
    # (merged 2026-11-04).
    opencode = prev.opencode.overrideAttrs (oldAttrs: {
      node_modules = oldAttrs.node_modules.overrideAttrs (_: {
        outputHash = "sha256-prx9dX7kUvs/E3zopkaPk5LXh3xJAy5sZeum/W8L7cA=";
      });
    });

    #pcloud = prev.pcloud.overrideAttrs (oldAttrs: {
    #  version = "unstable-2021-12-10";
    #  src = final.fetchFromGitHub {
    #    owner = "NixOS";
    #    repo = "nixpkgs";
    #    rev = "";
    #    sha256 = "sha256-6eMRFuZOLcoZd2hGw7QV+kAmzE5lK8uK6ZpGs4n7/zw=";
    #  };
    #});
  };

  # When applied, the unstable nixpkgs set (declared in the flake inputs) will
  # be accessible through 'pkgs.unstable'
  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
    };
  };
}
