{ ... }:
{
  # Android in a container (Linux stand-in for BlueStacks). Needs a kernel module
  # and a system service, so it can't live in home/. First run:
  #   sudo waydroid init -s GAPPS   (or without -s for no Google Play)
  #   waydroid show-full-ui
  virtualisation.waydroid.enable = true;
}
