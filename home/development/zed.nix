{ pkgs, ... }:
let
  # `zed` command alongside upstream's `zeditor`
  zedScript = pkgs.writeShellScriptBin "zed" ''
    exec ${pkgs.zed-editor}/bin/zeditor "$@"
  '';
in
{
  home.packages = [
    pkgs.zed-editor
    zedScript
  ];
}
