{ ... }:
{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "uninstall";
      upgrade = true;
      extraFlags = [
        "--force-cleanup"
      ];
    };
    brews = [
      "sf"
    ];
    casks = [
      "android-studio"
      "bettercapture"
      "brave-browser"
      "camo-studio"
      "copyq"
      "hammerspoon"
      "keepingyouawake"
      "orbstack"
      "raycast"
    ];
  };
}
