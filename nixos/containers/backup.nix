{
  config,
  pkgs,
  lib,
  user,
  ...
}:
let
  cfg = config.appContainers.backup;

  copyCommands = lib.concatStringsSep "\n" (
    lib.map (c: ''
      copyFromContainer ${lib.escapeShellArg c.name} ${lib.escapeShellArg c.containerPath} ${lib.escapeShellArg "${cfg.hostBackupFolder}/${c.backupFolderName}/"} ${
        lib.escapeShellArg (if c.stopService == null then "" else c.stopService)
      }
    '') cfg.containers
  );

  prepareBackupText = # bash
    ''
      copyFromContainer() {
        local CONTAINER_NAME="$1"
        local CONTAINER_PATH="$2"
        local HOST_DEST="$3"
        local SERVICE_NAME="$4"
        local stop_status=0
        local copy_status=0
        local start_status=0

        if [ -n "$SERVICE_NAME" ]; then
          echo "Stopping $SERVICE_NAME in $CONTAINER_NAME..."
          ${pkgs.nixos-container}/bin/nixos-container run "$CONTAINER_NAME" -- \
            systemctl stop "$SERVICE_NAME" || stop_status=$?
          if [ "$stop_status" -ne 0 ]; then
            echo "Failed to stop $SERVICE_NAME in $CONTAINER_NAME" >&2
            return "$stop_status"
          fi
        fi

        if [ ! -d "$HOST_DEST" ]; then
          mkdir -p "$HOST_DEST"
        fi
        echo "Copying files using machinectl from $CONTAINER_NAME: $CONTAINER_PATH -> $HOST_DEST"
        machinectl copy-from "$CONTAINER_NAME" "$CONTAINER_PATH" "$HOST_DEST" || copy_status=$?

        if [ -n "$SERVICE_NAME" ]; then
          echo "Starting $SERVICE_NAME in $CONTAINER_NAME..."
          ${pkgs.nixos-container}/bin/nixos-container run "$CONTAINER_NAME" -- \
            systemctl start "$SERVICE_NAME" || start_status=$?
          if [ "$start_status" -ne 0 ]; then
            echo "Failed to start $SERVICE_NAME in $CONTAINER_NAME" >&2
          fi
        fi

        if [ "$copy_status" -ne 0 ]; then
          return "$copy_status"
        fi
        return "$start_status"
      }
      ${copyCommands}
    '';

  prepareBackupScript = pkgs.writeShellApplication {
    name = "prepareBackup";
    runtimeInputs = with pkgs; [ bash ];
    text = prepareBackupText;
  };

  afterBackupScript = pkgs.writeShellApplication {
    name = "afterBackup";
    runtimeInputs = with pkgs; [
      bash
      curl
    ];
    text = ''
      WEBHOOK_URL="$1"
      if [ -n "$WEBHOOK_URL" ] && [ "$SERVICE_RESULT" = "success" ]; then
        curl -fsS "$WEBHOOK_URL" > /dev/null 2>&1 || true
      fi
      if [ -d ${cfg.hostBackupFolder} ]; then
        echo "Cleaning ${cfg.hostBackupFolder} ..."
        rm -rf ${cfg.hostBackupFolder}
      fi
    '';
  };

  localTargets = lib.filter (t: t.enabled && t.type == "local") cfg.targets;
  rcloneTargets = lib.filter (t: t.enabled && t.type == "rclone") cfg.targets;

  localMounts = lib.optionalAttrs (localTargets != [ ]) (
    lib.listToAttrs (
      lib.map (t: {
        name = "${t.mountPath}";
        value = {
          device = t.device;
          fsType = t.fsType;
          options = t.mountOptions;
        };
      }) localTargets
    )
  );
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages = [
      pkgs.rclone
      pkgs.restic
      prepareBackupScript
      afterBackupScript
    ];
    fileSystems = localMounts;
    services.restic.backups = lib.listToAttrs (
      lib.map (t: {
        name = "backup-${t.name}";
        value = {
          initialize = true;
          passwordFile = cfg.resticPassword;
          paths = [
            cfg.hostBackupFolder
            "/home/${user}/music"
            "/home/${user}/media"
          ];
          repository = if t.type == "local" then "${t.mountPath}/backups/" else "rclone:${t.remotePath}";
          timerConfig = {
            OnCalendar = t.schedule;
            Persistent = true;
          };
          backupPrepareCommand = prepareBackupText;
          backupCleanupCommand = "${afterBackupScript}/bin/afterBackup '${t.successWebhook}'";
          pruneOpts = t.prune;
          extraOptions = lib.optional (t.type == "rclone") "rclone.program=${pkgs.rclone}/bin/rclone";
        }
        // lib.optionalAttrs (t.type == "rclone") {
          rcloneConfigFile = t.rcloneConfig;
        };
      }) (localTargets ++ rcloneTargets)
    );
  };
}
