{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "hermes";
  # https://hub.docker.com/r/nousresearch/hermes-agent/tags — v0.23.2
  image = "docker.io/nousresearch/hermes-agent@sha256:d6746a084e9341baada483e3d6210444d3c1aeb7c130f0915150065fb2851459";
  hermesCapabilities = {
    SETUID = true;
    SETGID = true;
    CHOWN = true;
    DAC_OVERRIDE = true;
    FOWNER = true;
    SYS_ADMIN = true;
  };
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
    extraFlags = [
      "--capability=CAP_NET_ADMIN"
      "--capability=CAP_SYS_ADMIN"
    ];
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
              ;
            port = 8080;
          })
        ];

        age.secrets.forgejo-hermes-token = {
          file = ../secrets/forgejo-hermes-token.age;
          mode = "0444";
        };
        age.secrets.hermes-dashboard-auth = {
          file = ../secrets/hermes-dashboard-auth.age;
          mode = "0444";
        };
        age.secrets.hermes-matrix-env = {
          file = ../secrets/hermes-matrix-env.age;
          mode = "0444";
        };

        virtualisation.podman = {
          enable = true;
          defaultNetwork.settings.dns_enabled = true;
        };

        virtualisation.oci-containers = {
          backend = "podman";
          containers.hermes-agent = {
            autoStart = true;
            image = image;
            environment = {
              HERMES_HOME = "/opt/data";
            };
            environmentFiles = [ config.age.secrets.hermes-dashboard-auth.path ];
            volumes = [
              "hermes-data:/opt/data:rw"
              "${config.age.secrets.forgejo-hermes-token.path}:/run/secrets/forgejo-token:ro"
            ];
            # s6-overlay needs these capabilities for process supervision:
            #   SETUID/SETGID/CHOWN: privilege dropping
            #   DAC_OVERRIDE/FOWNER: create supervision lock files in /run/service
            #   SYS_ADMIN: privileged operations during service startup
            capabilities = hermesCapabilities;
            extraOptions = [
              "--tmpfs=/tmp:rw,noexec,nosuid,size=64M"
              "--tmpfs=/run:rw,nosuid,size=64M"
              "--restart=unless-stopped"
              # Share the NixOS container's network so the agent can reach
              # ollama at 192.168.100.25:11434 and tailscale DNS names.
              "--network=host"
            ];
            # Bind all interfaces so tailscale-serve can proxy, but authenticate:
            # the auth gate refuses non-loopback binds unless a provider is
            # configured — HERMES_DASHBOARD_BASIC_AUTH_* (from the age secret in
            # environmentFiles) satisfies it and `--insecure` is a no-op now.
            cmd = [
              "dashboard"
              "--port"
              "8080"
              "--host"
              "0.0.0.0"
              "--skip-build"
            ];
            autoRemoveOnStop = false;
          };

          # Matrix (and any future messaging gateway) runs as its own process
          # from the same image/volume, mirroring upstream docker-compose.yml.
          containers.hermes-gateway = {
            autoStart = true;
            image = image;
            environment = {
              HERMES_HOME = "/opt/data";
            };
            environmentFiles = [ config.age.secrets.hermes-matrix-env.path ];
            volumes = [
              "hermes-data:/opt/data:rw"
            ];
            capabilities = hermesCapabilities;
            extraOptions = [
              "--tmpfs=/tmp:rw,noexec,nosuid,size=64M"
              "--tmpfs=/run:rw,nosuid,size=64M"
              "--restart=unless-stopped"
              "--network=host"
            ];
            cmd = [
              "gateway"
              "run"
            ];
            autoRemoveOnStop = false;
          };
        };

        # Gateway owns the s6 data-volume setup; start it before the dashboard.
        systemd.services."podman-hermes-agent" = {
          after = [ "podman-hermes-gateway.service" ];
          wants = [ "podman-hermes-gateway.service" ];
        };

        environment.etc."containers/containers.conf".text = lib.mkForce ''
          [engine]

          [containers]
          keyring = false
        '';

        system.stateVersion = stateVersion;
      };
  };
}
