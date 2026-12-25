{
  pkgs,
  inputs,
  pkgs-unstable,
  ...
}:
{
  programs = {
    hyprland.enable = true;
    hyprland.package = pkgs-unstable.hyprland;
  };
  services = {
    blueman.enable = true;
    gnome = {
      gnome-keyring.enable = true;
      gcr-ssh-agent.enable = false;
    };
  };
  security.polkit.enable = true;

  environment.systemPackages = with pkgs-unstable; [
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default
    hyprland-qt-support
    libnotify
  ];
}
