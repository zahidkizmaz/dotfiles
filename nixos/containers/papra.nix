{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "papra";
  port = 1221;
  tsUrl = "https://${containerName}.quoll-ratio.ts.net";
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

        age.secrets.papra-env = {
          file = ../secrets/papra-env.age;
          owner = "root";
          mode = "0400";
        };

        services.papra = {
          enable = true;
          environment = {
            APP_BASE_URL = tsUrl;
            PORT = port;
          };
          environmentFiles = [ config.age.secrets.papra-env.path ];
        };

        system.stateVersion = stateVersion;
      };
  };
}
