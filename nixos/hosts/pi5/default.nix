{ inputs, ... }:
let
  stateVersion = "26.05";
in
inputs.nixos-raspberrypi.lib.nixosSystem {
  modules = [
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.base
    inputs.nixos-raspberrypi.nixosModules.raspberry-pi-5.bluetooth
    inputs.nixos-raspberrypi.nixosModules.sd-image
    inputs.agenix.nixosModules.default
    ./agenix.nix
    ./configuration.nix
    ./selfhost.nix
    ./hardware-configuration.nix
    ../../modules/attic-auto-builder.nix
    ../../modules/attic-client.nix
    ../../modules/better-shell.nix
    ../../modules/default-user.nix
    ../../modules/gc.nix
    ../../modules/home-assistant/default.nix
    ../../modules/nh.nix
    ../../modules/nix-settings.nix
    ../../modules/pi-resilience.nix
    ../../modules/pkgs-unstable.nix
    ../../modules/ssh.nix
    ../../modules/tailscale-exit-node.nix
    ../../modules/vm-variant.nix
    (import ../../containers/monitoring/alloy-log-report.nix { })
  ];
  specialArgs = {
    inherit inputs stateVersion;
    user = "pi";
  };
}
