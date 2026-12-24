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
    identityPaths = [ "/home/${user}/.config/age/zahid.key" ];
    secrets.fw13-nix-signing.file = ../../secrets/fw13-nix-signing.age;
  };
}
