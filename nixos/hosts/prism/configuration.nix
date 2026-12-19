# Prism: headless server, same role as coral (see ../../server/common.nix).
# Scaffolded from coral — adjust runner labels/urls and mounts when the
# device lands, and regenerate hardware-configuration.nix on it.
{
  config,
  pkgs,
  ...
}: {
  imports = [
    ../../server/common.nix
  ];

  networking.hostName = "prism";

  # Pin the Unraid server's address (see coral for why).
  networking.extraHosts = ''
    192.168.2.2 unraid.lan
  '';

  networking.firewall.allowedTCPPorts = [
    8123 #home-assistant with host networking
    5580 #matter-server with host networking
  ];

  my.server = {
    user = "alex";

    runners = {
      # TODO: adjust urls/token files/labels for prism. Display names must
      # stay unique per GitHub scope from coral's runners when `replace`
      # is on, so they are prefixed with the hostname here.
      alex = {
        url = "https://github.com/AlexanderTroyScott/servarr";
        # Create this file on the host: echo -n "TOKEN" | sudo tee /etc/nixos/alex.token && sudo chmod 600 /etc/nixos/alex.token
        tokenFile = "/etc/nixos/alex.token";
        name = "prism";
        labels = ["prism"];
        extraPackages = with pkgs; [docker];
      };
      actuary2026 = {
        url = "https://github.com/Actuary-LLC";
        # Create this file on the host: echo -n "TOKEN" | sudo tee /etc/nixos/actuary.token.2026 && sudo chmod 600 /etc/nixos/actuary.token.2026
        tokenFile = "/etc/nixos/actuary.token.2026";
        labels = ["traefik" "prism"];
        name = "prism2";
        workDir = "/home/alex/runner1";
        extraPackages = with pkgs; [
          docker
          docker-compose
        ];
        extraEnvironment = {
          RUNNER_ALLOW_RUNASROOT = "1";
          FORCE_JAVASCRIPT_ACTIONS_TO_NODE24 = "true";
        };
      };
    };

    # TODO: adjust for prism's actual shares if they differ from coral's.
    nfsMounts = [
      {
        path = "/mnt/user/docker/volumes";
        device = "192.168.2.2:/mnt/ssd/docker/volumes";
        options = ["nofail" "rw" "soft" "timeo=14"];
      }
      {
        path = "/mnt/user/library";
        device = "192.168.2.2:/mnt/user/library";
        options = ["x-systemd.automount" "noauto" "nofail" "rw" "soft" "sync"];
      }
      {
        path = "/mnt/user/vault";
        device = "192.168.2.2:/mnt/ssd/vault";
        options = ["x-systemd.automount" "noauto" "nofail" "rw" "soft" "sync"];
      }
      {
        path = "/mnt/user/scan";
        device = "192.168.2.2:/mnt/ssd/scan";
        options = ["x-systemd.automount" "noauto" "nofail" "rw" "soft" "sync"];
      }
    ];
  };

  system.stateVersion = "26.05"; # NixOS release at first install; do not change.
}
