{ pkgs, owner, ... }:
let
  # Autologin entry: same session as the greeter, but the screen is locked right away
  # (Noctalia follows logind's Lock signal). Only the boot-time autologin locks;
  # a normal login through the greeter runs mango-session directly.
  mangoAutologin = pkgs.writeShellScript "mango-autologin" ''
    export PATH=${pkgs.lib.makeBinPath [ pkgs.systemd pkgs.procps pkgs.coreutils ]}:$PATH
    (
      # wait (max ~60 s) until the Noctalia shell is up, then lock this session
      for _ in $(seq 60); do
        systemctl --user is-active --quiet noctalia.service && break
        sleep 1
      done
      sleep 2
      loginctl lock-session "$XDG_SESSION_ID"

      # Noctalia asks the (still locked) login keyring for secrets at startup, which pops
      # up a keyring password dialog. Unlocking the lock screen also unlocks the keyring
      # (PAM "login" -> pam_gnome_keyring); once that happened, close the now pointless
      # dialog. (No Noctalia restart: apps opened from its launcher live in its cgroup
      # and would be killed with it.)
      until [ "$(busctl --user get-property org.freedesktop.secrets \
          /org/freedesktop/secrets/collection/login org.freedesktop.Secret.Collection Locked 2>/dev/null)" = "b false" ]; do
        sleep 2
      done
      pkill -f '^/nix/store/[^ ]*/libexec/gcr-prompter' || true
    ) &
    exec mango-session
  '';
in
{
  # After boot (e.g. Wake-on-LAN from Home Assistant) log in once automatically, so the
  # desktop and Sunshine run and Moonlight can connect without anyone at the PC.
  # After logout the normal greeter appears.
  services.greetd.settings.initial_session = {
    user = owner;
    command = "${mangoAutologin}";
  };
}
