{
  stateVersion,
  localAddress,
  hostAddress,
  inputs,
  user,
  ...
}:
let
  containerName = "jellyfin";
  port = 8096;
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
      "/mnt/media" = {
        hostPath = "/home/${user}/media";
        isReadOnly = false;
      };
      "/dev/dri" = {
        hostPath = "/dev/dri";
        isReadOnly = false;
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

        # Intel VAAPI + OpenCL drivers for hardware transcoding / tone mapping (iGPU)
        hardware.graphics = {
          enable = true;
          extraPackages = with pkgs; [
            intel-media-driver
            intel-vaapi-driver
            intel-compute-runtime
            libvdpau-va-gl
          ];
        };

        # Match host render/video gids so the jellyfin user can open /dev/dri,
        # and join `users` group so it can write artworks/subtitles into the library.
        users.groups.render.gid = config.ids.gids.render;
        users.users.jellyfin.extraGroups = [
          "render"
          "video"
          "users"
        ];

        services.jellyfin = {
          enable = true;
          forceEncodingConfig = true;
          hardwareAcceleration = {
            enable = true;
            type = "vaapi";
            device = "/dev/dri/renderD128";
          };
          transcoding = {
            enableHardwareEncoding = true;
            enableToneMapping = true;
            hardwareDecodingCodecs = {
              h264 = true;
              hevc = true;
              hevc10bit = true;
              vp8 = true;
              vp9 = true;
              mpeg2 = true;
              vc1 = true;
            };
            hardwareEncodingCodecs = {
              hevc = true;
            };
          };
        };

        system.stateVersion = stateVersion;
      };
  };
}
