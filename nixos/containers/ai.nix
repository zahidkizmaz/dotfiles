{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "ai";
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

        # open-webui is unfree
        nixpkgs.config.allowUnfree = true;
        services = {
          open-webui = {
            enable = true;
            port = port;
          };
          ollama = {
            enable = true;
            loadModels = [
              "deepseek-r1:8b"
            ];
          };
        };

        system.stateVersion = stateVersion;
      };
  };
}
