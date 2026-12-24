{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "bao";
  port = 8200;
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

        # Bootstraps auto-unseal: the 32 raw bytes are exposed to the unit via
        # LoadCredential (systemd reads the root-owned agenix file), so the
        # key never enters the Nix store and no privileged chown is needed.
        age.secrets.openbao-seal-key.file = ../secrets/openbao-seal-key.age;

        services.openbao = {
          enable = true;
          settings = {
            ui = true;
            disable_mlock = true;
            api_addr = "https://bao.quoll-ratio.ts.net";
            cluster_addr = "http://127.0.0.1:8201";
            listener.default = {
              type = "tcp";
              address = "127.0.0.1:8200";
              # Tailscale terminates TLS and proxies plain HTTP to the backend.
              tls_disable = true;
            };
            storage.raft.path = "/var/lib/openbao";
            seal.static = {
              current_key_id = "1";
              current_key = "file:///run/credentials/openbao.service/seal_key";
            };
          };
        };

        systemd.services.openbao.serviceConfig.LoadCredential = [
          "seal_key:${config.age.secrets.openbao-seal-key.path}"
        ];

        # Tailscale terminates TLS; the listener is plain HTTP.
        environment.variables.BAO_ADDR = "http://127.0.0.1:8200";

        system.stateVersion = stateVersion;
      };
  };
}
