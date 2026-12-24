{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "paperless";
  tsUrl = "https://${containerName}.quoll-ratio.ts.net";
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
          paperless = {
            enable = true;
            port = port;
            database.createLocally = true;
            settings = {
              PAPERLESS_URL = tsUrl;
              PAPERLESS_ALLOWED_HOSTS = tsUrl;
              PAPERLESS_CSRF_TRUSTED_ORIGINS = tsUrl;
            };
            exporter = {
              enable = true;
              onCalendar = "01:30:00";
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
