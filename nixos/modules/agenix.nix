{
  inputs,
  user,
  pkgs-unstable,
  ...
}:
{
  environment.systemPackages = [
    inputs.agenix.packages.x86_64-linux.default
    pkgs-unstable.age
  ];

  age = {
    identityPaths = [ "/home/${user}/.config/age/lab.key" ];
    secrets = {
      tailscale-lab.file = ../secrets/tailscale-lab.age;
      restic-password.file = ../secrets/restic-password.age;
      rclone-config-filen.file = ../secrets/rclone-config-filen.age;
      fw13-nix-signing.file = ../secrets/fw13-nix-signing.age;
    };
  };
}
