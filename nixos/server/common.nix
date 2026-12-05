# Shared profile for headless servers (coral, prism).
# Provides everything these two boxes share; per-host differences are
# data in `my.server.*` (see modules/nixos/server.nix) plus each host's
# hardware-configuration.nix.
{
  inputs,
  outputs,
  lib,
  config,
  pkgs,
  ...
}: {
  imports = [../../modules/nixos/server.nix];

  nixpkgs = {
    overlays = [
      outputs.overlays.additions
      outputs.overlays.modifications
      outputs.overlays.unstable-packages
    ];
    config.allowUnfree = true;
  };

  nix = {
    registry = lib.mapAttrs (_: value: {flake = value;}) inputs;
    nixPath = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;
    settings = {
      experimental-features = ["nix-command" "flakes"];
      auto-optimise-store = true;
      trusted-users = ["root" config.my.server.user "@wheel"];
    };
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  boot.loader.systemd-boot.enable = lib.mkDefault true;
  boot.loader.efi.canTouchEfiVariables = lib.mkDefault true;

  networking = {
    networkmanager.enable = lib.mkDefault true;
    enableIPv6 = true;
    # Servers run with the firewall disabled (docker publishes its own ports).
    firewall.enable = false;
  };

  time.timeZone = lib.mkDefault "America/Chicago";
  i18n.defaultLocale = "en_US.UTF-8";

  users.users.${config.my.server.user} = {
    isNormalUser = true;
    extraGroups = ["wheel" "docker" "networkmanager"];
    # Bootstrap password, applied only when the account is first created.
    # Change it with `passwd` right after first login.
    initialPassword = "correcthorsebatterystaple";
    openssh.authorizedKeys.keys = [
      # Add your SSH public key here
    ];
  };

  # Console autologin for local access; everything else goes over SSH.
  services.getty.autologinUser = lib.mkDefault config.my.server.user;
  services.openssh.enable = true;

  environment.systemPackages = with pkgs; [
    wget
    git
    btop
    openssl
    unzip
    pciutils #lspci
    alacritty
    docker
    docker-sbx
    docker-compose
    glances
    opencode
    nfs-utils
    github-runner
  ];

  programs = {
    nix-ld.enable = true;
    mtr.enable = true;
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
  };

  virtualisation.docker = {
    enable = true;
    liveRestore = false;
    daemon.settings = {
      ipv6 = true;
      #data-root = "/var/lib/docker"; # move if a host keeps docker on another drive
    };
  };

  # (Optional) Enable Docker registry.
  services.dockerRegistry.enable = true;

  # Make NFS mounts usable before boot completes (initrd support).
  boot.initrd.supportedFilesystems = ["nfs"];
  boot.initrd.kernelModules = ["nfs"];

  # GitHub Actions self-hosted runners (see my.server.runners).
  services.github-runners =
    lib.mapAttrs (_: runner: {
      inherit (runner) name enable url tokenFile workDir extraPackages extraEnvironment;
      extraLabels = runner.labels;
      replace = true;
      serviceOverrides.ProtectHome = false;
      user = config.my.server.user;
    })
    config.my.server.runners;

  # NFS mounts (see my.server.nfsMounts).
  fileSystems = builtins.listToAttrs (map (mount: {
      name = mount.path;
      value = {
        inherit (mount) device fsType neededForBoot options;
      };
    })
    config.my.server.nfsMounts);
}
