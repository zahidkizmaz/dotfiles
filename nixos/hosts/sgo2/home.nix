{
  config,
  user,
  stateVersion,
  ...
}:
let
  workspaceKey = i: key: ''
    (
        modifiers: [Ctrl],
        key: "${key}",
        description: Some("Switch to workspace ${toString i}"),
    ): Workspace(${toString i}),
    (
        modifiers: [Ctrl, Shift],
        key: "${key}",
        description: Some("Move window to workspace ${toString i}"),
    ): MoveToWorkspace(${toString i}),
  '';
  workspaceKeys = [
    {
      key = "1";
      i = 1;
    }
    {
      key = "2";
      i = 2;
    }
    {
      key = "3";
      i = 3;
    }
    {
      key = "4";
      i = 4;
    }
    {
      key = "5";
      i = 5;
    }
    {
      key = "6";
      i = 6;
    }
    {
      key = "7";
      i = 7;
    }
    {
      key = "8";
      i = 8;
    }
    {
      key = "9";
      i = 9;
    }
    {
      key = "0";
      i = 10;
    }
  ];
  workspaceShortcuts = builtins.concatStringsSep "\n" (map (x: workspaceKey x.i x.key) workspaceKeys);
  cosmicFile = text: {
    force = true;
    text = text;
  };
  themeOverrides = prefix: {
    ".config/cosmic/${prefix}/v2/frosted" = cosmicFile "ExtremelyLow";
    ".config/cosmic/${prefix}/v2/frosted_windows" = cosmicFile "false";
    ".config/cosmic/${prefix}/v2/frosted_system_interface" = cosmicFile "false";
    ".config/cosmic/${prefix}/v2/frosted_panel" = cosmicFile "false";
    ".config/cosmic/${prefix}/v2/frosted_applets" = cosmicFile "false";
    ".config/cosmic/${prefix}/v2/frosted_maximized_apps" = cosmicFile "false";
  };
  dockOverrides = {
    ".config/cosmic/com.system76.CosmicPanel/v1/entries" = cosmicFile ''["Panel", "Dock"]'';
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/name" = cosmicFile ''"Dock"'';
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/anchor" = cosmicFile "Bottom";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/anchor_gap" = cosmicFile "false";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/layer" = cosmicFile "Top";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/keyboard_interactivity" = cosmicFile "OnDemand";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/size" = cosmicFile "L";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/output" = cosmicFile "All";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/background" = cosmicFile "ThemeDefault";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/plugins_wings" = cosmicFile "None";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/plugins_center" = cosmicFile ''
      Some([
          "com.system76.CosmicPanelLauncherButton",
          "com.system76.CosmicPanelWorkspacesButton",
          "com.system76.CosmicPanelAppButton",
          "com.system76.CosmicAppList",
          "com.system76.CosmicAppletMinimize",
      ])
    '';
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/size_wings" = cosmicFile "None";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/size_center" = cosmicFile "None";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/expand_to_edges" = cosmicFile "false";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/padding_override" = cosmicFile "None";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/spacing" = cosmicFile "0";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/border_radius_override" = cosmicFile "None";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/border_width" = cosmicFile "0.0";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/exclusive_zone" = cosmicFile "false";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/autohide" = cosmicFile "OnOverlap";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/autohide_behavior" = cosmicFile ''
      (
          wait_time: 1000,
          transition_time: 1,
          handle_size: 4,
          unhide_delay: 200,
      )
    '';
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/margin" = cosmicFile "0";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/opacity" = cosmicFile "1.0";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/autohover_delay_ms" = cosmicFile "Some(500)";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/padding_overlap" = cosmicFile "0.5";
    ".config/cosmic/com.system76.CosmicPanel.Dock/v1/keep_style_on_maximize" = cosmicFile "false";
    ".config/cosmic/com.system76.CosmicAppList/v1/favorites" = cosmicFile ''
      [
          "zen-beta",
          "foot",
          "com.system76.CosmicSettings",
          "brave-browser",
          "com.system76.CosmicAppLibrary",
          "com.system76.CosmicFiles",
      ]
    '';
  };
in
{
  home.username = "${user}";
  home.homeDirectory = "/home/${user}";

  imports = [
    ../../modules/home-manager/dconf-virt-manager-qemu.nix
    ../../modules/home-manager/nix-index-database.nix
    ../../modules/home-manager/zen/nixos.nix
  ];

  home.file = {
    # COSMIC reads defaults/system_actions from the user config dir; seed them
    # from the system profile so shortcuts work on a fresh COSMIC profile.
    ".config/cosmic/com.system76.CosmicSettings.Shortcuts/v1/defaults" = {
      force = true;
      source = config.lib.file.mkOutOfStoreSymlink "/run/current-system/sw/share/cosmic/com.system76.CosmicSettings.Shortcuts/v1/defaults";
    };
    ".config/cosmic/com.system76.CosmicSettings.Shortcuts/v1/system_actions" = {
      force = true;
      text = ''
        {
            AppLibrary: "cosmic-app-library",
            AppWindowSwitcher: "cosmic-launcher app-window-next",
            AppWindowSwitcherPrevious: "cosmic-launcher app-window-prev",
            BrightnessDown: "busctl --user call com.system76.CosmicSettingsDaemon /com/system76/CosmicSettingsDaemon com.system76.CosmicSettingsDaemon DecreaseDisplayBrightness",
            BrightnessUp: "busctl --user call com.system76.CosmicSettingsDaemon /com/system76/CosmicSettingsDaemon com.system76.CosmicSettingsDaemon IncreaseDisplayBrightness",
            DisplayToggle: "cosmic-osd display",
            InputSourceSwitch: "busctl --user call com.system76.CosmicSettingsDaemon /com/system76/CosmicSettingsDaemon com.system76.CosmicSettingsDaemon InputSourceSwitch",
            HomeFolder: "xdg-open ~",
            LogOut: "cosmic-osd log-out",
            Launcher: "cosmic-launcher",
            LockScreen: "loginctl lock-session",
            Mute: "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",
            MuteMic: "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",
            PlayPause: "playerctl play-pause",
            PlayNext: "playerctl next",
            PlayPrev: "playerctl previous",
            PowerOff: "cosmic-osd shutdown",
            Screenshot: "cosmic-screenshot",
            Suspend: "systemctl suspend",
            ScreenReader: "busctl --user call com.system76.CosmicSettingsDaemon /com/system76/CosmicSettingsDaemon com.system76.CosmicSettingsDaemon ScreenReader",
            Terminal: "foot",
            TouchpadToggle: "cosmic-osd touchpad",
            VolumeLower: "busctl --user call com.system76.CosmicSettingsDaemon /com/system76/CosmicSettingsDaemon com.system76.CosmicSettingsDaemon VolumeDown",
            VolumeRaise: "busctl --user call com.system76.CosmicSettingsDaemon /com/system76/CosmicSettingsDaemon com.system76.CosmicSettingsDaemon VolumeUp",
            WebBrowser: "xdg-open http://",
            WindowSwitcher: "cosmic-launcher alt-tab",
            WindowSwitcherPrevious: "cosmic-launcher shift-alt-tab",
            WorkspaceOverview: "cosmic-workspaces",
        }
      '';
    };
    ".config/cosmic/com.system76.CosmicSettings.Shortcuts/v1/custom" = {
      force = true;
      text = ''
        {
            (
                modifiers: [Super],
                key: "Return",
                description: Some("Open terminal"),
            ): Spawn("foot"),
            (
                modifiers: [Super],
                key: "q",
                description: Some("Close window"),
            ): Close,
            (
                modifiers: [Super],
                key: "w",
                description: Some("Close window"),
            ): Close,
            (
                modifiers: [Super, Shift],
                key: "m",
                description: Some("Exit session"),
            ): System(LogOut),
            (
                modifiers: [Super],
                key: "e",
                description: Some("Open file manager"),
            ): Spawn("thunar"),
            (
                modifiers: [Super],
                key: "r",
                description: Some("Open launcher"),
            ): System(Launcher),
            (
                modifiers: [Super],
                key: "space",
                description: Some("Open launcher"),
            ): System(Launcher),
            (
                modifiers: [Alt],
                key: "Tab",
                description: Some("Previous workspace"),
            ): PreviousWorkspace,
            (
                modifiers: [Super],
                key: "m",
                description: Some("Toggle fullscreen"),
            ): Fullscreen,
            (
                modifiers: [Super],
                key: "f",
                description: Some("Toggle floating"),
            ): ToggleWindowFloating,
            (
                modifiers: [Super, Shift],
                key: "x",
                description: Some("Toggle CopyQ"),
            ): Spawn("copyq toggle"),
            (
                modifiers: [Super, Shift],
                key: "p",
                description: Some("Screenshot region to clipboard and file"),
            ): Spawn("mkdir -p \"$HOME/Pictures/Screenshots\" && grim -g \"$(slurp)\" - | satty -f - --copy-command wl-copy -o \"$HOME/Pictures/Screenshots/$(date +%Y%m%d_%H%M%S).png\""),
            (
                modifiers: [Super, Ctrl],
                key: "q",
                description: Some("Lock screen"),
            ): System(LockScreen),
            ${workspaceShortcuts}
        }
      '';
    };
    ".config/cosmic/com.system76.CosmicComp/v1/workspaces" = {
      force = true;
      text = ''
        (
            workspace_mode: OutputBound,
            workspace_layout: Horizontal,
            action_on_typing: None,
            workspace_wraparound: true,
        )
      '';
    };
    ".config/cosmic/com.system76.CosmicComp/v1/input_touchpad" = {
      force = true;
      text = ''
        (
            state: Enabled,
            acceleration: Some((
                profile: Some(Flat),
                speed: 0.8,
            )),
            calibration: None,
            click_method: None,
            disable_while_typing: Some(true),
            left_handed: None,
            middle_button_emulation: None,
            rotation_angle: None,
            scroll_config: Some((
                method: None,
                natural_scroll: Some(true),
                scroll_button: None,
                scroll_factor: Some(0.5),
            )),
            tap_config: Some((
                enabled: true,
                button_map: None,
                drag: true,
                drag_lock: true,
            )),
            map_to_output: None,
        )
      '';
    };
    ".config/cosmic/com.system76.CosmicComp/v1/xkb_config" = {
      force = true;
      text = ''
        (
            rules: "",
            model: "",
            layout: "us,de",
            variant: ",qwerty",
            options: Some("caps:escape, grp:alt_shift_toggle"),
            repeat_delay: 600,
            repeat_rate: 25,
        )
      '';
    };
    ".config/cosmic/com.system76.CosmicComp/v1/appearance_settings" = cosmicFile ''
      (
          clip_floating_windows: false,
          clip_tiled_windows: false,
          shadow_tiled_windows: false,
      )
    '';
    ".config/cosmic/com.system76.CosmicComp/v1/cursor_shake_to_find" = cosmicFile "false";
    ".config/cosmic/com.system76.CosmicComp/v1/autotile" = cosmicFile "true";
    ".config/cosmic/com.system76.CosmicComp/v1/decoration_preference" = cosmicFile "ClientSide";
  }
  // themeOverrides "com.system76.CosmicTheme.Dark"
  // themeOverrides "com.system76.CosmicTheme.Light"
  // themeOverrides "com.system76.CosmicTheme.Dark.Builder"
  // themeOverrides "com.system76.CosmicTheme.Light.Builder"
  // dockOverrides;

  programs.home-manager.enable = true;
  home.stateVersion = stateVersion;
}
