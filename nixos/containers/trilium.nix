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
  containerName = "notes";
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
          trilium-server = {
            enable = true;
            package = pkgs-unstable.trilium-server;
            host = "localhost";
            port = port;
          };
        };
        nixpkgs.config.allowUnfreePredicate =
          pkg:
          builtins.elem (lib.getName pkg) [
            "trilium-server"
          ];
        system.stateVersion = stateVersion;
      };
  };
}
