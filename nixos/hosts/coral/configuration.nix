{
  config,
  pkgs,
  ...
}: {
  imports = [
    ../../server/common.nix
    # ./plex.nix # Plex Pass + Google Coral; enable when the plex NFS share is ready
  ];

  networking.hostName = "coral";

  # Pin the Unraid server's address: the router's DNS record for unraid.lan
  # has pointed at the wrong host, which breaks the NFS mounts that use it.
  networking.extraHosts = ''
    192.168.2.2 unraid.lan
  '';

  # The firewall is disabled in the server profile; list the ports the
  # containers below expect to reach anyway, for documentation.
  networking.firewall.allowedTCPPorts = [
    8123 #home-assistant with host networking
    5580 #matter-server with host networking
  ];

  my.server = {
    user = "actuary";

    runners = {
      alex = {
        url = "https://github.com/AlexanderTroyScott/servarr";
        # Create this file on the host: echo -n "TOKEN" | sudo tee /etc/nixos/alex.token && sudo chmod 600 /etc/nixos/alex.token
        tokenFile = "/etc/nixos/alex.token";
        name = "actuary";
        extraPackages = with pkgs; [docker];
      };
      actuary2026 = {
        url = "https://github.com/Actuary-LLC";
        # Create this file on the host: echo -n "TOKEN" | sudo tee /etc/nixos/actuary.token.2026 && sudo chmod 600 /etc/nixos/actuary.token.2026
        tokenFile = "/etc/nixos/actuary.token.2026";
        labels = ["traefik" "coral"];
        name = "actuary";
        workDir = "/tmp/runner1";
        extraPackages = with pkgs; [
          docker
          docker-compose
        ];
        extraEnvironment = {
          RUNNER_ALLOW_RUNASROOT = "1";
          FORCE_JAVASCRIPT_ACTIONS_TO_NODE24 = "true";
        };
      };
      actuary20262 = {
        url = "https://github.com/Actuary-LLC";
        tokenFile = "/etc/nixos/actuary.token.2026";
        labels = ["traefik" "coral"];
        name = "actuary2";
        workDir = "/tmp/runner2";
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

  system.stateVersion = "23.11"; # Did you read the comment?
}
