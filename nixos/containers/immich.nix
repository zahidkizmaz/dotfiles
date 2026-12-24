{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  pkgs-unstable,
  user,
  ...
}:
let
  containerName = "immich";
  port = 8080;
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

        services = {
          immich = {
            enable = true;
            package = pkgs-unstable.immich;
            port = port;
            host = "0.0.0.0";
            database = {
              enable = true;
            };
          };
          postgresql = {
            enable = true;
            package = pkgs.postgresql_18;
          };
        };

        system.stateVersion = stateVersion;
      };
  };
}
