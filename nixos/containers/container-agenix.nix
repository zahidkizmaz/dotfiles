{ inputs, ... }:
{
  imports = [ inputs.agenix.nixosModules.default ];

  age.identityPaths = [ "/etc/age/containers.key" ];
}
