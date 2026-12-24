{ config, user, ... }:

{
  imports = [
    ../../modules/host-networking.nix
    ../../containers
  ];

  # Auto-create bind mount host directories
  # media dirs group-writable (`users`) so the jellyfin container can write
  # artwork/subtitles/trickplay back into the library.
  systemd.tmpfiles.rules = [
    "d /home/${user}/books 0755 ${user} users -"
    "d /home/${user}/media 0775 ${user} users -"
    "d /home/${user}/media/movies 0775 ${user} users -"
    "d /home/${user}/media/tvshows 0775 ${user} users -"
    "d /home/${user}/media/music 0775 ${user} users -"
    "d /home/${user}/media/photos 0775 ${user} users -"
  ];

  # Host networking (NAT + host tailscale)
  hostNetworking = {
    enable = true;
    externalInterface = "enp2s0";
    tailscaleAuthKey = config.age.secrets.tailscale-lab.path;
  };

  # Containers enabled on this host (IPs are centrally defined in containers/default.nix)
  appContainers = {
    enable = true;
    containers = {
      immich = {
        enable = true;
        hostname = "immich";
      };
      searx = {
        enable = true;
        hostname = "search";
      };
      karakeep = {
        enable = true;
        hostname = "keep";
      };
      stirling-pdf = {
        enable = true;
        hostname = "pdf";
      };
      navidrome = {
        enable = true;
        hostname = "music";
      };
      monitoring = {
        enable = true;
        hostname = "monitoring";
      };
      paperless = {
        enable = true;
        hostname = "paperless";
      };
      mealie = {
        enable = true;
        hostname = "meal";
      };
      ntfy = {
        enable = true;
        hostname = "ntfy";
      };
      uptime-kuma = {
        enable = true;
        hostname = "status";
      };
      dns = {
        enable = true;
        hostname = "dns";
      };
      watch = {
        enable = true;
        hostname = "watch";
      };
      trilium = {
        enable = true;
        hostname = "notes";
      };
      forgejo = {
        enable = true;
        hostname = "forgejo";
      };
      runner = {
        enable = true;
        hostname = "runner";
      };
      attic = {
        enable = true;
        hostname = "attic";
      };
      books = {
        enable = true;
        hostname = "books";
      };
      opengym = {
        enable = true;
        hostname = "gym";
      };
      vaultwarden = {
        enable = true;
        hostname = "vault";
      };
      matrix = {
        enable = true;
        hostname = "matrix";
      };
      jellyfin = {
        enable = true;
        hostname = "jellyfin";
      };
      bao = {
        enable = true;
        hostname = "bao";
      };
      mcphub = {
        enable = true;
        hostname = "mcp";
      };
      papra = {
        enable = true;
        hostname = "papra";
      };
    };

    # Backup with multiple targets (local drive + filen remote)
    backup = {
      enable = true;
      resticPassword = config.age.secrets.restic-password.path;
      targets = [
        {
          name = "local";
          type = "local";
          enabled = true;
          mountPath = "/backup";
          device = "/dev/disk/by-label/backup-drive";
          fsType = "btrfs";
          mountOptions = [
            "defaults"
            "noatime"
            "nofail"
            "compress=zstd"
          ];
          schedule = "03:00";
          prune = [ "--keep-daily 3" ];
          successWebhook = "https://status.quoll-ratio.ts.net/api/push/8kR99oH7iUybBZngZSHjhnHGvP4RsW2n?status=up&msg=OK&ping=";
        }
        {
          name = "filen";
          type = "rclone";
          enabled = true;
          rcloneConfig = config.age.secrets.rclone-config-filen.path;
          remotePath = "filen-backend:backups/";
          schedule = "Fri *-*-* 04:30:00";
          prune = [ "--keep-weekly 3" ];
          successWebhook = "https://status.quoll-ratio.ts.net/api/push/cZZIgM4jInHDWQLDR6uKbWEInIHBujIu?status=up&msg=OK&ping=";
        }
      ];
      containers = [
        {
          name = "immich";
          containerPath = "/var/lib/immich";
          backupFolderName = "immich";
        }
        {
          name = "trilium";
          containerPath = "/var/lib/trilium";
          backupFolderName = "trilium";
        }
        {
          name = "vaultwarden";
          containerPath = "/var/lib/vaultwarden";
          backupFolderName = "vaultwarden";
          stopService = "vaultwarden";
        }
        {
          name = "paperless";
          containerPath = "/var/lib/paperless/export";
          backupFolderName = "paperless";
        }
        {
          name = "mealie";
          containerPath = "/var/lib/private/mealie";
          backupFolderName = "mealie";
        }
        {
          name = "uptime-kuma";
          containerPath = "/var/lib/private/uptime-kuma";
          backupFolderName = "uptime-kuma";
        }
        {
          name = "karakeep";
          containerPath = "/var/lib/karakeep";
          backupFolderName = "karakeep";
        }
        {
          name = "monitoring";
          containerPath = "/var/lib/grafana/data";
          backupFolderName = "grafana";
        }
        {
          name = "forgejo";
          containerPath = "/var/lib/forgejo";
          backupFolderName = "forgejo";
        }
        {
          name = "books";
          containerPath = "/var/lib/calibre-server";
          backupFolderName = "calibre";
        }
        {
          name = "books";
          containerPath = "/var/lib/calibre-web";
          backupFolderName = "calibre-web";
        }
        {
          name = "opengym";
          containerPath = "/var/lib/opengym/data";
          backupFolderName = "opengym";
        }
        {
          name = "jellyfin";
          containerPath = "/var/lib/jellyfin";
          backupFolderName = "jellyfin";
        }
        {
          name = "bao";
          containerPath = "/var/lib/openbao";
          backupFolderName = "bao";
        }
        {
          name = "mcphub";
          containerPath = "/var/lib/mcphub";
          backupFolderName = "mcphub";
        }
        {
          name = "papra";
          containerPath = "/var/lib/papra";
          backupFolderName = "papra";
          stopService = "papra";
        }
      ];
    };
  };
}
