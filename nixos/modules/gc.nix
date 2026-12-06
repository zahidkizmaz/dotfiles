{ ... }:
{
  # Automatic scheduled GC. The store is already hard-linked from substitution,
  # and `nix.optimise.automatic` holds the exclusive store lock for a long time,
  # which blocks nixos-rebuild activation ("waiting for exclusive access to the
  # Nix store"). If you ever want to dedupe manually: `nix-store --optimise`.
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
}
