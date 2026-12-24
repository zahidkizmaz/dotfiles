{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "mcphub";
  port = 3000;
  dataDir = "/var/lib/mcphub";
  tsUrl = "https://mcp.quoll-ratio.ts.net";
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

        age.secrets.mcphub-env = {
          file = ../secrets/mcphub-env.age;
          owner = "root";
          mode = "0400";
        };

        virtualisation.podman = {
          enable = true;
          defaultNetwork.settings.dns_enabled = true;
        };

        virtualisation.oci-containers = {
          backend = "podman";
          containers.mcphub = {
            autoStart = true;
            # mcphub v1.3.10 (standard image; -full adds Docker/Rust/Playwright)
            # https://hub.docker.com/r/samanhappy/mcphub/tags
            image = "docker.io/samanhappy/mcphub:1.3.10@sha256:f23d64e8fad15f2c2f8467659d89e90e0e431924949388ebfb43e508ffde22a8";
            environmentFiles = [ config.age.secrets.mcphub-env.path ];
            environment = {
              NODE_ENV = "production";
              PORT = toString port;
              TRUST_PROXY = "1";
              # Bind localhost only; reachable solely via tailscale-serve.
              MCPHUB_HOST = "127.0.0.1";
              # Public URL for dashboard links and OAuth callbacks.
              INSTALL_BASE_URL = tsUrl;
              ALLOWED_ORIGINS = tsUrl;
              # No phone-home: skip the mcphub.app + npm-registry update check.
              DISABLE_UPDATE_CHECK = "true";
              # Fail-closed on command-injection / reverse-shell / cloud-metadata
              # credential-theft patterns in tools/call arguments.
              TOOL_CALL_GUARD_ENABLED = "true";
            };
            volumes = [ "${dataDir}:/app/data:rw" ];
            extraOptions = [
              "--restart=unless-stopped"
              # Share the NixOS container network so tailscale-serve can reach
              # MCPHub via localhost:3000.
              "--network=host"
              "--security-opt=no-new-privileges"
              "--cap-drop=ALL"
            ];
            autoRemoveOnStop = false;
          };
        };

        systemd.tmpfiles.rules = [
          "d ${dataDir} 0700 root root -"
        ];

        # No session keyring inside the container namespace; disable it.
        virtualisation.containers.containersConf.settings.containers.keyring = false;

        system.stateVersion = stateVersion;
      };
  };
}
