{ pkgs, inputs, ... }:
{
  environment.systemPackages = [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  age = {
    identityPaths = [ "/home/pi/.config/age/pi4b.key" ];
    secrets = {
      tailscale-pi4b.file = ../../secrets/tailscale-pi4b.age;
    };
  };
}
