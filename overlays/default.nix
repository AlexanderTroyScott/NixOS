# This file defines overlays
{inputs, ...}: let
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
in {
  inherit additions modifications;

  # When applied, the unstable nixpkgs set (declared in the flake inputs) will
  # be accessible through 'pkgs.unstable'
  unstable-packages = final: _prev: {
    unstable = import inputs.nixpkgs {
      system = final.stdenv.hostPlatform.system;
      config.allowUnfree = true;
      # Apply our overlay tweaks here too. desktop.nix pulls packages from
      # pkgs.unstable; without this, overrides in `modifications` (hash fixes
      # etc.) silently do not apply to them.
      overlays = [additions modifications];
    };
  };
}
