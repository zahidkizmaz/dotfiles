{ lib, pkgs, ... }:
let
  download-dotfiles = pkgs.writeShellApplication {
    name = "download-dotfiles";
    runtimeInputs = with pkgs; [
      bash
      gitMinimal
    ];
    text = builtins.readFile ../bin/download-dotfiles.sh;
  };
  link-dotfiles = pkgs.writeShellApplication {
    name = "link-dotfiles";
    runtimeInputs = with pkgs; [
      bash
      gitMinimal
      stow
    ];
    text = builtins.readFile ../bin/link-dotfiles.sh;
  };
  daily-update = pkgs.writeShellApplication {
    name = "daily-update";
    runtimeInputs = with pkgs; [ bash ];
    text = builtins.readFile ../bin/daily-update.sh;
  };
  netlimit = pkgs.writeShellApplication {
    name = "netlimit";
    runtimeInputs = with pkgs; [
      bash
      iproute2
      gawk
    ];
    text = builtins.readFile ../bin/netlimit.sh;
  };
  copy-age-key = pkgs.writeShellApplication {
    name = "copy-age-key";
    runtimeInputs = with pkgs; [
      bash
      coreutils
      openssh
    ];
    text = builtins.readFile ../bin/copy-age-key.sh;
  };
in
{
  environment.systemPackages =
    with pkgs;
    [
      gitMinimal
      gh
      gh-dash

      download-dotfiles
      link-dotfiles
      daily-update
      copy-age-key
    ]
    ++ lib.optional stdenv.hostPlatform.isLinux netlimit;
}
