{ pkgs, ... }:
{
  # Moonlight: stream the workstation desktop (Sunshine, system/services/remote-access.nix)
  home.packages = [ pkgs.moonlight-qt ];
}
