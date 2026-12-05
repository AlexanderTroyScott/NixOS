# Home config for prism's user. The shared headless-server home profile
# (git identity, GitHub SSH, nixos-push) lives in home-manager/server-home.nix.
{...}: {
  imports = [../../../home-manager/server-home.nix];

  home = {
    username = "alex";
    homeDirectory = "/home/alex";
    stateVersion = "26.05";
  };
}
