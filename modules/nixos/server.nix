# Options shared by headless server hosts (coral, prism).
# Imported automatically by nixos/server/common.nix; fill in `my.server.*`
# in each host's configuration.nix.
{lib, ...}: let
  inherit (lib) mkOption types;
in {
  options.my.server = {
    user = mkOption {
      type = types.str;
      example = "actuary";
      description = ''
        Primary login user for the server. Created with wheel/docker/
        networkmanager access and added to nix's trusted-users.
      '';
    };

    runners = mkOption {
      type = types.attrsOf (types.submodule ({name, ...}: {
        options = {
          name = mkOption {
            type = types.str;
            default = name;
            description = "Runner display name registered with GitHub.";
          };
          enable = mkOption {
            type = types.bool;
            default = true;
            description = "Whether to enable this runner.";
          };
          url = mkOption {
            type = types.str;
            example = "https://github.com/AlexanderTroyScott/servarr";
            description = "Repository or organization the runner registers with.";
          };
          tokenFile = mkOption {
            type = types.str;
            example = "/etc/nixos/alex.token";
            description = ''
              Path to a file (created manually on the host) containing a
              fine-grained PAT with self-hosted runner access.
            '';
          };
          labels = mkOption {
            type = types.listOf types.str;
            default = [];
            description = "Extra labels in addition to GitHub's defaults.";
          };
          workDir = mkOption {
            type = types.nullOr types.str;
            default = null;
            description = "Working directory for workflow checkouts (defaults to the systemd runtime directory).";
          };
          extraPackages = mkOption {
            type = types.listOf types.package;
            default = [];
            description = "Packages added to the runner service's PATH.";
          };
          extraEnvironment = mkOption {
            type = types.attrsOf types.str;
            default = {};
            description = "Extra environment variables for the runner service.";
          };
        };
      }));
      default = {};
      description = ''
        GitHub Actions self-hosted runners, keyed by a unique id. Each runs
        as `my.server.user` with `replace = true` and relaxed systemd
        sandboxing (ProtectHome=false), matching the deployed servers.
      '';
    };

    nfsMounts = mkOption {
      type = types.listOf (types.submodule {
        options = {
          path = mkOption {
            type = types.str;
            example = "/mnt/user/vault";
            description = "Local mount point.";
          };
          device = mkOption {
            type = types.str;
            example = "192.168.2.2:/mnt/ssd/vault";
            description = "NFS export, host:path.";
          };
          fsType = mkOption {
            type = types.str;
            default = "nfs4";
            description = "NFS filesystem type.";
          };
          options = mkOption {
            type = types.listOf types.str;
            default = ["nofail" "rw"];
            description = "Mount options.";
          };
          neededForBoot = mkOption {
            type = types.bool;
            default = false;
            description = "Whether the mount is required before switching root.";
          };
        };
      });
      default = [];
      description = "NFS mounts from the Unraid server.";
    };
  };
}
