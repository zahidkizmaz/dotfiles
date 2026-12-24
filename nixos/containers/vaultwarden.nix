{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "vaultwarden";
  tailscaleHostname = "vault";
  webPort = 8222;
  tsUrl = "https://${tailscaleHostname}.quoll-ratio.ts.net";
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
            port = webPort;
          })
        ];

        services.vaultwarden = {
          enable = true;
          config = {
            DOMAIN = tsUrl;
            ROCKET_ADDRESS = "127.0.0.1";
            ROCKET_PORT = webPort;
            SIGNUPS_ALLOWED = false;
          };
        };

        system.stateVersion = stateVersion;
      };
  };
}
