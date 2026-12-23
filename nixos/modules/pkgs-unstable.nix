{ pkgs, inputs, ... }:
{
  _module.args.pkgs-unstable = import inputs.nixpkgs-unstable {
    inherit (pkgs.stdenv.hostPlatform) system;
    config.allowUnfreePredicate =
      pkg:
      builtins.elem (inputs.nixpkgs-unstable.lib.getName pkg) [
        "android-studio"
      ];
  };
}
