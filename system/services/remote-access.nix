{ lib, ... }:
let
  # Wired LAN card. Twingate traffic arrives here too (connectors run on the Pi, 192.168.2.1).
  lan = "enp37s0";
in
{
  # ── SSH: password login for gianluca ────────────────────────────────────────
  # The PC is only reachable via the LAN and Twingate, never from the internet.
  # sshd itself plus the ha-power user/key/forced command live in /etc/nixos/local/workstation.nix
  # (untouched). That file sets PasswordAuthentication = false, hence mkForce here.
  # AllowUsers is a list and merges: ha-power@192.168.2.1 (from local) + gianluca.
  services.openssh.settings = {
    PasswordAuthentication = lib.mkForce true;
    KbdInteractiveAuthentication = lib.mkForce true;
    PermitRootLogin = "no";
    AllowUsers = [ "gianluca" ];
  };

  services.fail2ban = {
    enable = true;
    # Never ban the Pi: Home Assistant and all Twingate sessions come from it
    ignoreIP = [ "127.0.0.0/8" "::1" "192.168.2.1" ];
  };

  # ── Sunshine (Moonlight host) ───────────────────────────────────────────────
  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;     # KMS capture fallback; wlroots screencopy works without it
    openFirewall = false;   # ports opened below, only on the LAN card
  };

  networking.firewall.interfaces.${lan} = {
    allowedTCPPorts = [ 47984 47989 47990 48010 ];
    allowedUDPPortRanges = [{ from = 47998; to = 48000; }];
  };
}
