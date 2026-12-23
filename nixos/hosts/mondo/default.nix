{ inputs, ... }:
let
  system = "aarch64-darwin";
  stateVersion = "26.05";
in
inputs.nix-darwin.lib.darwinSystem {
  modules = [
    inputs.home-manager.darwinModules.home-manager
    ./configuration.nix
    ./gui-applications.nix
    ./homebrew.nix
    ./packages.nix
    ../../modules/ai.nix
    ../../modules/hangar.nix
    ../../modules/cli-tools.nix
    ../../modules/documentation.nix
    ../../modules/dotfiles.nix
    ../../modules/nix-settings.nix
    ../../modules/nvim.nix
    ../../modules/pkgs-unstable.nix
    ../../modules/terminal.nix
  ];
  specialArgs = {
    inherit inputs system stateVersion;
    user = "zahidkizmaz";
  };
}
