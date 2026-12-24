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
  containerName = "keep";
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
          karakeep = {
            enable = true;
            package = pkgs-unstable.karakeep;
            extraEnvironment = {
              PORT = toString port;
              DISABLE_NEW_RELEASE_CHECK = "true";
            };
          };
        };

        system.stateVersion = stateVersion;
      };
  };
}
