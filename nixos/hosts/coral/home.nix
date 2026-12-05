# Home config for coral's user. The shared headless-server home profile
# (git identity, GitHub SSH, nixos-push) lives in home-manager/server-home.nix.
{...}: {
  imports = [../../../home-manager/server-home.nix];

  home = {
    username = "actuary";
    homeDirectory = "/home/actuary";
    stateVersion = "23.05";
  };
}
