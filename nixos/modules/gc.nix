{ ... }:
{
  # `nh clean all` removes old generations across system and user profiles and
  # stale gcroots. The store is already hard-linked from substitution, and
  # enabling `--optimise` holds the exclusive store lock for a long time.
  programs.nh.clean = {
    enable = true;
    dates = "weekly";
    extraArgs = "--keep 3 --keep-since 4d";
  };
}
