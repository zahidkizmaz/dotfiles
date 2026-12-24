{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "opengym";
  webPort = 8080;
  port = webPort;
  dataPath = "/var/lib/opengym/data";
  mediaPath = "/var/lib/opengym/media";
  projectDir = "/opt/opengym";
  opengymSrc = fetchGit {
    url = "https://github.com/DuarteSantos8/openGym";
    rev = "97f0c91925106f505838e22e7cdc9ce49a323deb";
    shallow = true;
  };
  opengymEnv = ''
    RP_ID=gym.quoll-ratio.ts.net
    ORIGIN=https://gym.quoll-ratio.ts.net
    RP_NAME=openGym
    WEB_PORT=${toString webPort}
    NGINX_PORT=${toString webPort}
    COMPOSE_PROFILES=mcp
    MCP=on
  '';
in
{
  containers.${containerName} = {
    autoStart = true;
    privateNetwork = true;
    privateUsers = "identity";
    enableTun = true;
    ephemeral = false;
    hostAddress = hostAddress;
    localAddress = localAddress;
    bindMounts = {
      "/etc/age/lab.key" = {
        hostPath = "/home/${user}/.config/age/lab.key";
        isReadOnly = true;
      };
    };
    config =
      {
        config,
        pkgs,
        lib,
        ...
      }:
      {
        imports = [
          ./container-common.nix
          (import ./container-tailscale.nix {
            inherit
              config
              inputs
              lib
              pkgs
              port
              ;
          })
        ];

        virtualisation.podman = {
          enable = true;
          defaultNetwork.settings.dns_enabled = true;
        };

        environment.systemPackages = with pkgs; [
          podman-compose
          rsync
        ];

        systemd.tmpfiles.rules = [
          "d ${projectDir} 0755 root root -"
          "d ${dataPath} 0755 root root -"
          "d ${mediaPath} 0755 root root -"
        ];

        systemd.services.opengym-setup = {
          description = "Sync openGym source and env";
          wantedBy = [ "multi-user.target" ];
          before = [ "opengym-compose.service" ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };
          script = ''
            set -euo pipefail
            mkdir -p ${projectDir} ${dataPath} ${mediaPath}
            ${pkgs.rsync}/bin/rsync -a --delete \
              --exclude=/data --exclude=/media --exclude=/coach-auth \
              --exclude=/.env --exclude=/.git \
              ${opengymSrc}/ ${projectDir}/
            # nginx resolves the api/mcp service names at request time (variable
            # proxy_pass), so it needs a resolver. Docker's embedded DNS
            # (127.0.0.11) does not exist under Podman: aardvark-dns listens on
            # the compose network's gateway. Ensure the network exists and read
            # its gateway instead of hardcoding a subnet-dependent address.
            net=opengym_default
            ${pkgs.podman}/bin/podman network inspect "$net" >/dev/null 2>&1 \
              || ${pkgs.podman}/bin/podman network create "$net" >/dev/null
            gw=$(${pkgs.podman}/bin/podman network inspect "$net" --format '{{(index .Subnets 0).Gateway}}')
            {
              printf %s ${lib.escapeShellArg opengymEnv}
              printf 'RESOLVER=%s\n' "$gw"
            } > ${projectDir}/.env
            ${pkgs.coreutils}/bin/ln -sfn ${dataPath} ${projectDir}/data
            ${pkgs.coreutils}/bin/ln -sfn ${mediaPath} ${projectDir}/media
          '';
        };

        systemd.services.opengym-compose = {
          description = "openGym podman compose up";
          unitConfig = {
            StartLimitIntervalSec = 600;
            StartLimitBurst = 10;
          };
          wantedBy = [ "multi-user.target" ];
          after = [
            "network-online.target"
            "opengym-setup.service"
          ];
          wants = [ "network-online.target" ];
          requires = [ "opengym-setup.service" ];
          path = with pkgs; [
            podman
            podman-compose
          ];
          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
            WorkingDirectory = projectDir;
            # registry/DNS can be transient at boot (tailscale still
            # logging in); retry in background instead of blocking boot.
            Restart = "on-failure";
            RestartSec = 60;
            ExecStart = "${pkgs.podman-compose}/bin/podman-compose -f ${projectDir}/docker-compose.yml --profile mcp up -d --build";
            ExecStop = "${pkgs.podman-compose}/bin/podman-compose -f ${projectDir}/docker-compose.yml down";
          };
        };

        environment.etc."containers/containers.conf".text = lib.mkForce ''
          [engine]

          [containers]
          keyring = false
        '';

        # podman-compose builds upstream images that FROM unqualified short
        # names (e.g. nginx/nginx-unprivileged, node). Resolve them via docker.io.
        environment.etc."containers/registries.conf".text = ''
          unqualified-search-registries = ["docker.io"]
        '';

        system.stateVersion = stateVersion;
      };
  };
}
