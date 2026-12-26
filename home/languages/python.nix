{ pkgs, ... }:
{
  # Python 3 with pip (plain pkgs.python3 ships without the pip module)
  home.packages = [
    (pkgs.python3.withPackages (ps: with ps; [
      pip
    ]))
  ];
}
