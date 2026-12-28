{ pkgs, pkgs-unstable, ... }:
let
  # PR #183 (auto-start fingerprint auth) merged upstream; track latest master
  # until nixpkgs-unstable catches up. version must match what the binary
  # reports so versionCheckHook passes.
  noctalia-greeter = pkgs-unstable.noctalia-greeter.overrideAttrs (_: {
    version = "1.7.3";
    src = pkgs-unstable.fetchFromGitHub {
      owner = "noctalia-dev";
      repo = "noctalia-greeter";
      rev = "a04fae5435fa98f2cb6404e63593801ad0d37026";
      hash = "sha256-x781SYrYsYcHHNUC5mR31okEQ8IfvwZAs3BrYD3U3t4=";
    };
  });
in
{
  config.services.displayManager.noctalia-greeter = {
    enable = true;
    package = noctalia-greeter;
    # The greeter's wlroots compositor reads XCursor themes only, not hyprcursor.
    cursorTheme = {
      package = pkgs.rose-pine-cursor;
      name = "BreezeX-RosePine-Linux";
    };
    settings = {
      # PR #183: start pam_fprintd when the password step appears, no Enter needed.
      auth.auto_start_pam = true;
      # Empty submit still allowed to reach PAM (passwordless/smartcard).
      auth.allow_empty_password = true;
      appearance.scheme = "Catppuccin";
      cursor.size = 18;
      keyboard.layout = "us";
    };
  };
}
