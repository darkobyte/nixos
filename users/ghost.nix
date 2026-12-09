# Amnesic account (system/privacy/ghost.nix): home folder lives in RAM and is wiped
# at logout, every connection goes through Tor (bridges) or nowhere.
# Run `ghost-check` after logging in to verify all of it.
{
  fullName = "ghost";

  # No sudo: an admin could simply turn the protections off
  admin = false;

  # Turns on the RAM home, the Tor-only firewall and the rest of system/privacy/ghost.nix
  ghost = true;

  # Fixed: the firewall matches this account by uid
  uid = 1500;

  # First login only; change it right away with `sudo passwd ghost` from your own account
  initialPassword = "ghost";

  # From assets/wallpapers/
  wallpaper = "ghost.jpg";

  apps = [
    "browsers/firefox.nix"
    "privacy/ghost.nix"
  ];

  hosts = {
    laptop = [ ];
  };
}
