{ pkgs, inputs, ... }:
{
  environment.systemPackages = [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  age = {
    identityPaths = [
      "/home/pi/.config/age/pi4b.key"
      "/home/pi/.config/age/lab.key"
    ];
    secrets = {
      tailscale-pi4b.file = ../../secrets/tailscale-pi4b.age;
    };
  };
}
