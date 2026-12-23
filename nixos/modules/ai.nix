{
  pkgs,
  inputs,
  pkgs-unstable,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  llm-agents-pkgs = inputs.llm-agents.packages.${system};
in
{
  environment = {
    systemPackages =
      (with llm-agents-pkgs; [
        opencode
        pi
        rtk
      ])
      ++ (with pkgs-unstable; [
        infisical
        ollama
      ]);
  };
}
