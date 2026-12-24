{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.openbaoAgent;
in
{
  options.openbaoAgent = {
    enable = lib.mkEnableOption "OpenBao agent rendering MCP credentials";

    role = lib.mkOption {
      type = lib.types.str;
      description = ''
        AppRole name suffix. Reads the agenix secrets
        `openbao-approle-<role>-role-id` and `openbao-approle-<role>-secret-id`.
      '';
    };

    secrets = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = ''
        MCP credentials to render, as attribute name -> KV v2 API path.
        Renders `/run/openbao-agent/mcp-<name>` from the path's `token` field.
      '';
      example = {
        mcphub = "secret/data/mcp/mcphub/fw13";
      };
    };

    address = lib.mkOption {
      type = lib.types.str;
      default = "https://bao.quoll-ratio.ts.net";
      description = "OpenBao server address.";
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets = {
      "openbao-approle-${cfg.role}-role-id" = {
        file = ../secrets/openbao-approle-${cfg.role}-role-id.age;
        owner = "root";
        mode = "0400";
      };
      "openbao-approle-${cfg.role}-secret-id" = {
        file = ../secrets/openbao-approle-${cfg.role}-secret-id.age;
        owner = "root";
        mode = "0400";
      };
    };

    environment.systemPackages = [ pkgs.openbao ];

    services.openbao-agent.instances.mcp = {
      user = "root";
      group = "users";
      settings = {
        vault.address = cfg.address;
        auto_auth.method = [
          {
            type = "approle";
            config = {
              role_id_file_path = config.age.secrets."openbao-approle-${cfg.role}-role-id".path;
              secret_id_file_path = config.age.secrets."openbao-approle-${cfg.role}-secret-id".path;
              remove_secret_id_file_after_reading = false;
            };
          }
        ];
        template = lib.mapAttrsToList (name: path: {
          destination = "/run/openbao-agent/mcp-${name}";
          contents = "{{ with secret \"${path}\" }}{{ .Data.data.token }}{{ end }}";
          perms = "0440";
        }) cfg.secrets;
      };
    };
  };
}
