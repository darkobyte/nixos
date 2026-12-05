{ pkgs, ... }:
{
  # Wine prefix manager. The nixpkgs wrapper is an FHS env that already ships the
  # 32/64-bit Wine libs plus gamemode, gamescope and mangohud for the per-bottle toggles.
  home.packages = [
    # Drop the "unofficial package, don't report bugs upstream" popup on every launch
    (pkgs.bottles.override { removeWarningPopup = true; })
  ];
}
