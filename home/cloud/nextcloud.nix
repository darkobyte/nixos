{ pkgs, ... }:
{
  # Nextcloud desktop sync client, started automatically with the graphical session
  # (tray icon only, no main window). Tokens are stored in GNOME Keyring
  # (system/desktop/keyring.nix).
  services.nextcloud-client = {
    enable = true;
    startInBackground = true;
  };

  # Also on PATH / in the app launcher for opening the settings window manually
  home.packages = [ pkgs.nextcloud-client ];

  # Start after the Noctalia bar so the tray icon has a host to register with
  systemd.user.services.nextcloud-client.Unit.After = [ "noctalia.service" ];

  # Wait until the login keyring is unlocked before starting. After a normal login the
  # greeter unlocks it right away; after the boot-time autologin (system/desktop/autologin.nix)
  # it happens when the lock screen is unlocked (PAM "login" -> pam_gnome_keyring). Without
  # this, Nextcloud asks for the keyring password in a popup.
  systemd.user.services.nextcloud-client.Service = {
    ExecStartPre = "${pkgs.writeShellScript "wait-for-keyring" ''
      until [ "$(${pkgs.systemd}/bin/busctl --user get-property org.freedesktop.secrets \
          /org/freedesktop/secrets/collection/login org.freedesktop.Secret.Collection Locked 2>/dev/null)" = "b false" ]; do
        sleep 2
      done
    ''}";
    TimeoutStartSec = "infinity";
  };
}
