{ inputs, ... }:
let
  system = "x86_64-linux";
  stateVersion = "26.05";
in
inputs.nixpkgs.lib.nixosSystem {
  system = "${system}";
  modules = [
    inputs.agenix.nixosModules.default
    inputs.disko.nixosModules.disko
    inputs.home-manager.nixosModules.home-manager
    "${inputs.nixpkgs}/nixos/modules/image/images.nix"
    inputs.nixos-hardware.nixosModules.framework-13-7040-amd
    ./configuration.nix
    ../../modules/agenix.nix
    ../../modules/attic-client.nix
    ../../modules/ai.nix
    ../../modules/bluetooth.nix
    ../../modules/bootloader-systemd.nix
    ../../modules/chromium-based-browsers.nix
    ../../modules/cli-tools.nix
    ../../modules/desktop-user.nix
    ../../modules/documentation.nix
    ../../modules/dotfiles.nix
    ../../modules/fingerprint.nix
    ../../modules/gc.nix
    ../../modules/gui-applications.nix
    ../../modules/hangar.nix
    ../../modules/hyprland.nix
    ../../modules/ios-camera.nix
    ../../modules/latest-kernel.nix
    ../../modules/ld.nix
    ../../modules/ledger.nix
    ../../modules/login-manager-noctalia.nix
    ../../modules/nh.nix
    ../../modules/nix-settings.nix
    ../../modules/nvim.nix
    ../../modules/openbao-agent.nix
    ../../modules/pkgs-unstable.nix
    ../../modules/podman.nix
    ../../modules/ppd.nix
    ../../modules/printer.nix
    ../../modules/sound-pipewire.nix
    ../../modules/ssh.nix
    ../../modules/tailscale.nix
    ../../modules/terminal.nix
    ../../modules/virt-manager.nix
    ../../modules/vm-variant.nix
    ../../modules/wayland-desktop-environment.nix
    ../../modules/wlan.nix
    ../../modules/xdg-mime.nix
  ];
  specialArgs = {
    inherit inputs system stateVersion;
    user = "zahid";
  };
}
