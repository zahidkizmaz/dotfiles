{
  inputs,
  pkgs,
  pkgs-unstable,
  user,
  ...
}:
{
  environment.systemPackages = [
    inputs.agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs-unstable.age
  ];

  age = {
    identityPaths = [ "/home/${user}/.config/age/lab.key" ];
    secrets = {
      tailscale-lab.file = ../../secrets/tailscale-lab.age;
      restic-password.file = ../../secrets/restic-password.age;
      rclone-config-filen.file = ../../secrets/rclone-config-filen.age;
    };
  };
}
