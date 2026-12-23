{ inputs, ... }:
let
  system = "x86_64-linux";
  stateVersion = "26.05";
in
inputs.nixpkgs.lib.nixosSystem {
  system = "${system}";
  modules = [
    inputs.nixos-hardware.nixosModules.microsoft-surface-go
    inputs.home-manager.nixosModules.home-manager
    ./configuration.nix
    ../../modules/better-shell.nix
    ../../modules/bluetooth.nix
    ../../modules/bootloader-systemd.nix
    ../../modules/chromium-based-browsers.nix
    ../../modules/cli-tools.nix
    ../../modules/default-user.nix
    ../../modules/documentation.nix
    ../../modules/dotfiles.nix
    ../../modules/gc.nix
    ../../modules/gnome.nix
    ../../modules/gui-applications.nix
    ../../modules/nh.nix
    ../../modules/nix-settings.nix
    ../../modules/nvim.nix
    ../../modules/pkgs-unstable.nix
    ../../modules/sound-pipewire.nix
    ../../modules/ssd.nix
    ../../modules/ssh.nix
    ../../modules/suspend-then-hibernate.nix
    ../../modules/tailscale.nix
    ../../modules/terminal.nix
    ../../modules/vm-variant.nix
    ../../modules/waydroid.nix
    ../../modules/wayland-env.nix
    ../../modules/wlan.nix
    ../../modules/home-assistant/home_assistant_desktop_entry.nix
  ];
  specialArgs = {
    inherit inputs system stateVersion;
    user = "go2";
  };
}
