{ pkgs, user, ... }:
{
  environment.systemPackages = [
    pkgs.dix
    pkgs.nvd
  ];

  programs.nh = {
    enable = true;
    flake = "/home/${user}/dotfiles";
  };
}
