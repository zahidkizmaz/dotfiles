{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "search";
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

        age = {
          identityPaths = [ "/etc/age/lab.key" ];
          secrets = {
            searx-secret = {
              file = ../secrets/searx-secret.age;
            };
          };
        };

        services.searx = {
          enable = true;
          redisCreateLocally = true;
          environmentFile = config.age.secrets.searx-secret.path;
          settings = {
            use_default_settings = true;
            server = {
              port = port;
              bind_address = "0.0.0.0";
              secret_key = "$SEARX_SECRET_KEY";
            };
            search = {
              formats = [
                "html"
                "json"
              ];
            };
            engines = [
              {
                name = "wolframalpha";
                disabled = false;
              }
              {
                name = "mojeek";
                disabled = false;
              }
              {
                name = "qwant";
                disabled = false;
              }
              {
                name = "bing";
                disabled = false;
              }
              {
                name = "mwmbl";
                disabled = false;
              }
              {
                name = "wikipedia";
                disabled = false;
              }
            ];
          };
          limiterSettings = {
            botdetection.ip_limit = {
              link_token = true;
            };
          };
        };

        system.stateVersion = stateVersion;
      };
  };
}
