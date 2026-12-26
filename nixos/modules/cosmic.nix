{ pkgs, ... }:
{
  services = {
    desktopManager.cosmic = {
      enable = true;
      xwayland.enable = true;
      # Exclude non-essential COSMIC apps; keep the session/panel/settings core.
      # `foot` provides the terminal.
    };
    displayManager = {
      cosmic-greeter.enable = true;
      defaultSession = "cosmic";
    };
    gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = false;
    };
    geoclue2.enable = false;
    avahi.enable = false;
    orca.enable = false;
    switcherooControl.enable = false;
  };

  # COSMIC's xwayland option only adds xwayland/xrdb to its core package list.
  # The generic NixOS option adds /share/X11 (X11 fonts) and the configured package.
  programs.xwayland.enable = true;

  environment = {
    systemPackages = with pkgs; [
      copyq
      grim
      playerctl
      satty
      slurp
      wl-clipboard
    ];
    sessionVariables.TERMINAL = "foot";
    # Exclude non-essential COSMIC apps; keep the session/panel/settings core.
    # `foot` provides the terminal.
    cosmic.excludePackages = with pkgs; [
      cosmic-edit
      cosmic-player
      cosmic-reader
      cosmic-term
      cosmic-viewer
    ];
  };

  systemd.tmpfiles.rules = [
    "d /var/lib/cosmic-greeter/.local 0755 cosmic-greeter cosmic-greeter -"
    "d /var/lib/cosmic-greeter/.local/state 0755 cosmic-greeter cosmic-greeter -"
    "d /var/lib/cosmic-greeter/.local/state/cosmic 0755 cosmic-greeter cosmic-greeter -"
    "d /var/lib/cosmic-greeter/.local/state/cosmic/com.system76.CosmicOSK 0755 cosmic-greeter cosmic-greeter -"
    "d /var/lib/cosmic-greeter/.local/state/cosmic/com.system76.CosmicOSK/v1 0755 cosmic-greeter cosmic-greeter -"
    "f /var/lib/cosmic-greeter/.local/state/cosmic/com.system76.CosmicOSK/v1/ime_activation 0644 cosmic-greeter cosmic-greeter - false"
    "f /var/lib/cosmic-greeter/.local/state/cosmic/com.system76.CosmicOSK/v1/function_row 0644 cosmic-greeter cosmic-greeter - true"
  ];

  xdg = {
    terminal-exec = {
      enable = true;
      settings.default = [ "foot.desktop" ];
    };

    mime.defaultApplications = {
      "text/html" = "zen-beta.desktop";
      "application/xhtml+xml" = "zen-beta.desktop";
      "application/x-extension-htm" = "zen-beta.desktop";
      "application/x-extension-html" = "zen-beta.desktop";
      "application/x-extension-shtml" = "zen-beta.desktop";
      "application/x-extension-xht" = "zen-beta.desktop";
      "application/x-extension-xhtml" = "zen-beta.desktop";
      "x-scheme-handler/http" = "zen-beta.desktop";
      "x-scheme-handler/https" = "zen-beta.desktop";
      "x-scheme-handler/about" = "zen-beta.desktop";
      "x-scheme-handler/unknown" = "zen-beta.desktop";
    };
  };
}
