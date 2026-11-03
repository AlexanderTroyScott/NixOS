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

    # gtk2 is being removed from nixpkgs (NixOS/nixpkgs#410814) and now errors
    # at eval. OnlyOffice 9.4 doesn't actually need gtk2; upstream dropped it in
    # NixOS/nixpkgs#582158 (merged 2026-11-02). Remove this override once the
    # pinned nixos-unstable includes that commit.
    onlyoffice-desktopeditors = prev.onlyoffice-desktopeditors.override {
      gtk2 = null;
    };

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
