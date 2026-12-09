{ lib, pkgs, hostUsers, ... }:
{
  # users.mutableUsers = true ensures that system activation never resets or alters passwords
  users.mutableUsers = true;

  # One account per users/<name>.nix that lists this host. Removing it from there
  # removes the account on the next switch; the home folder is left on disk.
  users.users = lib.mapAttrs (name: user: let ghost = user.ghost or false; in {
    isNormalUser = true;
    description = user.fullName or name;
    uid = user.uid or null;
    shell = pkgs.zsh;
    # Ghost accounts (system/privacy/ghost.nix) may not change the network setup
    extraGroups = lib.optional (!ghost) "networkmanager"
      ++ lib.optional user.admin "wheel" ++ [
      "video"
      "input"
      "dialout"
      "uucp"
      "plugdev"
      "audio"
    ];
    # Ghost accounts must fully stop at logout, that is what wipes their RAM home
    linger = !ghost;
    # First login only (users/<name>.nix); change it afterwards with `passwd`
    initialPassword = user.initialPassword or null;
  }) hostUsers;

  programs.zsh.enable = true;
}
