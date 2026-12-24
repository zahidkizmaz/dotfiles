{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  port = 3000;
  containerName = "vane";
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
              port
              ;
          })
        ];

        virtualisation.podman = {
          enable = true;
          defaultNetwork.settings.dns_enabled = true;
        };

        virtualisation.oci-containers = {
          backend = "podman";
          containers.vane = {
            autoStart = true;
            # https://hub.docker.com/r/itzcrazykns1337/vane/tags
            image = "docker.io/itzcrazykns1337/vane@sha256:0b61bf0d4470e9f2a9c71f794b72fab6e5a612177172770684c158a461f6896e";
            environment = {
              # Make Vane listen on all interfaces, not just the hostname
              # address (127.0.0.2), so tailscale-serve can reach it via
              # localhost:3000.
              HOSTNAME = "0.0.0.0";
              SEARXNG_API_URL = "https://search.quoll-ratio.ts.net/";
            };
            volumes = [
              "vane-data:/home/vane/data:rw"
            ];
            extraOptions = [
              "--restart=unless-stopped"
              # Share the NixOS container's network so Vane can reach
              # ollama at 192.168.100.25:11434 and searxng via
              # search.quoll-ratio.ts.net.
              "--network=host"
            ];
            autoRemoveOnStop = false;
          };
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
