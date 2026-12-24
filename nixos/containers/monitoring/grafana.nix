{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "monitoring";
  port = 3000;
  lokiPort = 3100;
  prometheusPort = 9090;
  lokiProxyPort = 3101;
  prometheusProxyPort = 9091;
  domain = "${containerName}.quoll-ratio.ts.net";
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
          ../container-common.nix
          (import ../container-tailscale.nix {
            inherit
              config
              inputs
              lib
              pkgs
              port
              ;
          })
          (import ../tailscale-serve.nix {
            inherit pkgs;
            tailscalePort = lokiPort;
            localPort = lokiProxyPort;
          })
          (import ../tailscale-serve.nix {
            inherit pkgs;
            tailscalePort = prometheusPort;
            localPort = prometheusProxyPort;
          })
        ];

        age.secrets.grafana-secret-key = {
          file = ../../secrets/grafana-secret-key.age;
        };

        services = {
          # Tailscale is transport only. nginx exposes the write endpoints and
          # 403s everything else, so the read APIs are never reachable off-host:
          # Grafana is the sole reader via loopback. Write auth is layered on
          # later (see pi4b constraint); until then writes are open.
          nginx = {
            enable = true;
            serverTokens = false;
            clientMaxBodySize = "8m";
            recommendedProxySettings = true;
            commonHttpConfig = ''
              client_body_timeout 15s;
              client_header_timeout 15s;
              keepalive_timeout 30s;
              send_timeout 30s;
              reset_timedout_connection on;
            '';
            virtualHosts."loki" = {
              listen = [
                {
                  addr = "127.0.0.1";
                  port = lokiProxyPort;
                }
              ];
              locations."= /loki/api/v1/push" = {
                extraConfig = ''
                  limit_except POST { deny all; }
                '';
                proxyPass = "http://127.0.0.1:${toString lokiPort}";
              };
              locations."/".return = "403";
            };
            virtualHosts."prometheus" = {
              listen = [
                {
                  addr = "127.0.0.1";
                  port = prometheusProxyPort;
                }
              ];
              locations."= /api/v1/write" = {
                extraConfig = ''
                  limit_except POST { deny all; }
                '';
                proxyPass = "http://127.0.0.1:${toString prometheusPort}";
              };
              locations."/".return = "403";
            };
          };
          prometheus = {
            enable = true;
            port = prometheusPort;
            listenAddress = "127.0.0.1";
            extraFlags = [ "--web.enable-remote-write-receiver" ];
          };
          loki = {
            enable = true;
            configuration = {
              auth_enabled = false;
              server = {
                http_listen_address = "127.0.0.1";
                http_listen_port = lokiPort;
              };
              common = {
                replication_factor = 1;
                ring = {
                  instance_addr = "127.0.0.1";
                  kvstore = {
                    store = "inmemory";
                  };
                  replication_factor = 1;
                };
                path_prefix = "/var/lib/loki";
              };
              analytics = {
                reporting_enabled = false;
              };
              schema_config = {
                configs = [
                  {
                    from = "2020-05-15";
                    store = "tsdb";
                    object_store = "filesystem";
                    schema = "v13";
                    index = {
                      prefix = "index_";
                      period = "24h";
                    };
                  }
                ];
              };
              storage_config = {
                filesystem = {
                  directory = "/var/lib/loki/chunks";
                };
              };
              compactor = {
                working_directory = "/var/lib/loki/compactor";
                retention_enabled = true;
                retention_delete_delay = "2h"; # Delay before deletion
                retention_delete_worker_count = 100; # Number of concurrent deletes
                delete_request_store = "filesystem";
              };
              limits_config = {
                retention_period = "7d"; # Retain logs for 7 days
                volume_enabled = true; # Enable volume API for Grafana Loki plugin
              };
            };
          };
          grafana = {
            enable = true;
            settings = {
              security = {
                secret_key = "\${__file{${config.age.secrets.grafana-secret-key.path}}}";
              };
              analytics = {
                enabled = false;
                reporting_enabled = false;
                check_for_updates = false;
                check_for_plugin_updates = false;
                feedback_links_enabled = false;
              };
              server = {
                domain = domain;
                http_port = port;
                root_url = "https://${domain}";
              };
            };
            provision.datasources.settings = {
              apiVersion = 1;
              prune = true;
              datasources = [
                {
                  name = "Loki";
                  type = "loki";
                  basicAuth = false;
                  isDefault = true;
                  orgId = 1;
                  version = 1;
                  url = "http://127.0.0.1:${toString lokiPort}";
                }
                {
                  name = "Prometheus";
                  type = "prometheus";
                  basicAuth = false;
                  isDefault = false;
                  orgId = 1;
                  version = 1;
                  url = "http://127.0.0.1:${toString prometheusPort}";
                }
              ];
            };
          };
        };

        system.stateVersion = stateVersion;
      };
  };
}
