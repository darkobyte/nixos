{ config, lib, pkgs, hostUsers, ... }:
# Amnesic, Tor-only accounts: every users/<name>.nix with `ghost = true` on this host.
#  - Home is a tmpfs mounted when the account's user manager starts (login) and
#    unmounted when it stops (logout). Nothing in it ever touches the disk.
#  - All its traffic is forced through Tor by the firewall (matched by uid). What can't
#    go through Tor (UDP, ICMP, IPv6) is rejected, so if Tor is down nothing gets out.
#  - Tor itself connects through bridges (obfs4, Snowflake), so the network doesn't see Tor.
# Does nothing on hosts without such an account.
let
  ghosts = lib.filterAttrs (_: u: u.ghost or false) hostUsers;
  ghostList = lib.attrValues ghosts;
  uidOf = u: toString u.uid;
  usersGid = toString config.users.groups.users.gid;

  transPort = 9040;   # services.tor.client.transparentProxy
  dnsPort = 9053;     # services.tor.client.dns

  # Official Snowflake bridges, from the Snowflake client's torrc:
  # https://gitlab.torproject.org/tpo/anti-censorship/pluggable-transports/snowflake/-/raw/main/client/torrc
  snowflakeBridges = [
    "snowflake 192.0.2.3:80 2B280B23E1107BB62ABFC40DDCC8824814F80A72 fingerprint=2B280B23E1107BB62ABFC40DDCC8824814F80A72 url=https://1098762253.rsc.cdn77.org/ fronts=www.cdn77.com,www.phpmyadmin.net ice=stun:stun.antisip.com:3478,stun:stun.epygi.com:3478,stun:stun.uls.co.za:3478,stun:stun.voipgate.com:3478,stun:stun.mixvoip.com:3478,stun:stun.nextcloud.com:3478,stun:stun.bethesda.net:3478,stun:stun.nextcloud.com:443 utls-imitate=hellorandomizedalpn"
    "snowflake 192.0.2.4:80 8838024498816A039FCBBAB14E6F40A0843051FA fingerprint=8838024498816A039FCBBAB14E6F40A0843051FA url=https://1098762253.rsc.cdn77.org/ fronts=www.cdn77.com,www.phpmyadmin.net ice=stun:stun.antisip.com:3478,stun:stun.epygi.com:3478,stun:stun.uls.co.za:3478,stun:stun.voipgate.com:3478,stun:stun.mixvoip.com:3478,stun:stun.nextcloud.com:3478,stun:stun.bethesda.net:3478,stun:stun.nextcloud.com:443 utls-imitate=hellorandomizedalpn"
  ];

  # Built-in obfs4 bridges shipped with Tor Browser (pt_config.json in tor-browser-build).
  # Snowflake depends on WebRTC volunteers and stalls on some networks; obfs4 is plain
  # scrambled TCP. Tor uses whichever bridges answer.
  obfs4Bridges = [
    "obfs4 192.95.36.142:443 CDF2E852BF539B82BD10E27E9115A31734E378C2 cert=qUVQ0srL1JI/vO6V6m/24anYXiJD3QP2HgzUKQtQ7GRqqUvs7P+tG43RtAqdhLOALP7DJQ iat-mode=1"
    "obfs4 37.218.245.14:38224 D9A82D2F9C2F65A18407B1D2B764F130847F8B5D cert=bjRaMrr1BRiAW8IE9U5z27fQaYgOhX1UCmOpg2pFpoMvo6ZgQMzLsaTzzQNTlm7hNcb+Sg iat-mode=0"
    "obfs4 85.31.186.98:443 011F2599C0E9B27EE74B353155E244813763C3E5 cert=ayq0XzCwhpdysn5o0EyDUbmSOx3X/oTEbzDMvczHOdBJKlvIdHHLJGkZARtT4dcBFArPPg iat-mode=0"
    "obfs4 85.31.186.26:443 91A6354697E6B02A386312F68D82CF86824D3606 cert=PBwr+S8JTVZo6MPdHnkTwXJPILWADLqfMGoVvhZClMq/Urndyd42BwX9YFJHZnBB3H0XCw iat-mode=0"
    "obfs4 193.11.166.194:27015 2D82C2E354D531A68469ADF7F878FA6060C6BACA cert=4TLQPJrTSaDffMK7Nbao6LC7G9OW/NHkUwIdjLSS3KYf0Nv4/nQiiI8dY2TcsQx01NniOg iat-mode=0"
    "obfs4 193.11.166.194:27020 86AC7B8D430DAC4117E9F42C9EAED18133863AAF cert=0LDeJH4JzMDtkJJrFphJCiPqKx7loozKN7VNfuukMGfHO0Z8OGdzHVkhVAOfo1mUdv9cMg iat-mode=0"
    "obfs4 193.11.166.194:27025 1AE2C08904527FEA90C4C4F8C1083EA59FBC6FAF cert=ItvYZzW5tn6v3G4UnQa6Qz04Npro6e81AP70YujmK/KXwDFPTs3aHXcHp4n8Vt6w/bv8cA iat-mode=0"
    "obfs4 209.148.46.65:443 74FAD13168806246602538555B5521A0383A1875 cert=ssH+9rP8dG2NLDN2XuFw63hIO/9MNNinLmxQDpVa+7kTOa9/m+tGWT1SmSYpQ9uTBGa6Hw iat-mode=0"
    "obfs4 146.57.248.225:22 10A6CD36A537FCE513A322361547444B393989F0 cert=K1gDtDAIcUfeLqbstggjIw2rtgIKqdIhUlHp82XRqNSq/mtAjp1BIC9vHKJ2FAEpGssTPw iat-mode=0"
    "obfs4 45.145.95.6:27015 C5B7CD6946FF10C5B3E89691A7D3F2C122D2117C cert=TD7PbUO0/0k6xYHMPW3vJxICfkMZNdkRrb63Zhl5j9dW3iRGiCx0A7mPhe5T2EDzQ35+Zw iat-mode=0"
    "obfs4 51.222.13.177:80 5EDAC3B810E12B01F6FD8050D2FD3E277B289A08 cert=2uplIpLQ0q9+0qMFrK5pkaYRDOe460LL9WHBvatgkuRr/SL31wBOEupaMMJ6koRE6Ld0ew iat-mode=0"
  ];

  forGhosts = f: lib.concatMapStringsSep "\n" f ghostList;

  # Own chains, hooked first into OUTPUT, so a firewall reload never duplicates them
  firewallUp = ''
    for ipt in iptables ip6tables; do
      $ipt -w -N ghost-out 2>/dev/null || true
      $ipt -w -F ghost-out
      $ipt -w -D OUTPUT -j ghost-out 2>/dev/null || true
      $ipt -w -I OUTPUT 1 -j ghost-out
    done
    iptables -w -t nat -N ghost-nat 2>/dev/null || true
    iptables -w -t nat -F ghost-nat
    iptables -w -t nat -D OUTPUT -j ghost-nat 2>/dev/null || true
    iptables -w -t nat -I OUTPUT 1 -j ghost-nat

    ${forGhosts (u: ''
      # ${u.name}: DNS to Tor's resolver, local traffic untouched, every TCP connection to Tor
      iptables -w -t nat -A ghost-nat -m owner --uid-owner ${uidOf u} -p udp --dport 53 -j REDIRECT --to-ports ${toString dnsPort}
      iptables -w -t nat -A ghost-nat -m owner --uid-owner ${uidOf u} -d 127.0.0.0/8 -j RETURN
      iptables -w -t nat -A ghost-nat -m owner --uid-owner ${uidOf u} -p tcp --syn -j REDIRECT --to-ports ${toString transPort}

      # Only local destinations (which now include the Tor redirects) are allowed; everything
      # else is refused. Matched by address, not `-o lo`: the filter sees the interface
      # chosen before the redirect (e.g. wlp1s0), so `-o lo` would block Tor too.
      iptables -w -A ghost-out -m owner --uid-owner ${uidOf u} -d 127.0.0.0/8 -j ACCEPT
      iptables -w -A ghost-out -m owner --uid-owner ${uidOf u} -j REJECT
      ip6tables -w -A ghost-out -m owner --uid-owner ${uidOf u} -d ::1 -j ACCEPT
      ip6tables -w -A ghost-out -m owner --uid-owner ${uidOf u} -j REJECT
    '')}
  '';

  firewallDown = ''
    for ipt in iptables ip6tables; do
      $ipt -w -D OUTPUT -j ghost-out 2>/dev/null || true
      $ipt -w -F ghost-out 2>/dev/null || true
      $ipt -w -X ghost-out 2>/dev/null || true
    done
    iptables -w -t nat -D OUTPUT -j ghost-nat 2>/dev/null || true
    iptables -w -t nat -F ghost-nat 2>/dev/null || true
    iptables -w -t nat -X ghost-nat 2>/dev/null || true
  '';
in
lib.mkIf (ghosts != { }) {
  assertions = lib.mapAttrsToList (name: u: {
    assertion = u ? uid;
    message = "users/${name}.nix: a ghost account needs a fixed `uid` (the firewall matches it)";
  }) ghosts;

  # ── Tor ───────────────────────────────────────────────────────────────────
  services.tor = {
    enable = true;
    client = {
      enable = true;
      transparentProxy.enable = true;   # TransPort 127.0.0.1:9040
      dns.enable = true;                # DNSPort 127.0.0.1:9053 (.onion works too)
    };
    settings = {
      UseBridges = true;
      ClientTransportPlugin = [
        "obfs4 exec ${pkgs.obfs4}/bin/lyrebird"
        "snowflake exec ${pkgs.snowflake}/bin/client"
      ];
      Bridge = obfs4Bridges ++ snowflakeBridges;
    };
  };

  # ── Firewall: Tor or nothing ──────────────────────────────────────────────
  networking.firewall.extraCommands = firewallUp;
  networking.firewall.extraStopCommands = firewallDown;

  # ── RAM home, wiped at logout ─────────────────────────────────────────────
  # Underneath the tmpfs the folder belongs to root and is read-only: if the mount
  # ever failed, the account could not write to disk at all.
  systemd.tmpfiles.rules = lib.concatMap (u: [
    "d /home/${u.name} 0555 root root -"
    # /tmp is RAM (below); /var/tmp is on disk, so these accounts may not write there
    "a+ /var/tmp - - - - u:${uidOf u}:r-x"
  ]) ghostList;

  users.users = lib.mapAttrs (_: _: { createHome = lib.mkForce false; }) ghosts;

  systemd.services = lib.mkMerge ([{
    # Name lookups normally go through nscd, which would resolve them as root, outside
    # the firewall rules. Locked out of it, glibc resolves inside the process itself,
    # so the query leaves as this uid and lands on Tor's DNSPort.
    # Before start: an ExecStartPost makes systemd wait for a PID file nsncd never writes.
    nscd.serviceConfig.ExecStartPre =
      map (u: "+${pkgs.acl}/bin/setfacl -m u:${uidOf u}:--- /run/nscd") ghostList;
    # /tmp is RAM now (below); Nix builds keep using the disk
    nix-daemon.environment.TMPDIR = "/var/tmp";
  }] ++ map (u:
    let
      home = "/home/${u.name}";
      userManager = "user@${uidOf u}.service";
      hmService = "home-manager-${u.name}";
    in {
      "ghost-home-${u.name}" = {
        description = "RAM home for ${u.name}";
        # Mounted before the user manager starts (login), unmounted when it stops (logout)
        requiredBy = [ userManager ];
        before = [ userManager ];
        partOf = [ userManager ];
        # Never pull the home away under a running session during `rebuild`
        restartIfChanged = false;
        path = [ pkgs.util-linux pkgs.findutils ];
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
        };
        script = ''
          mountpoint -q ${home} && umount -l ${home}
          mount -t tmpfs -o size=50%,mode=0700,uid=${uidOf u},gid=${usersGid},nosuid,nodev ghost-${u.name} ${home}
        '';
        preStop = ''
          umount -l ${home} || true
          find /tmp /dev/shm -xdev -mindepth 1 -user ${uidOf u} -delete 2>/dev/null || true
        '';
      };

      # Home Manager writes the desktop config into the fresh tmpfs on every login
      ${hmService} = {
        requires = [ "ghost-home-${u.name}.service" ];
        after = [ "ghost-home-${u.name}.service" ];
        partOf = [ "ghost-home-${u.name}.service" ];
        wantedBy = [ userManager ];
        before = [ userManager ];
      };
    }) ghostList);

  # Leftover processes would keep the session (and the RAM home) alive after logout
  services.logind.settings.Login = {
    KillUserProcesses = true;
    KillOnlyUsers = lib.concatStringsSep " " (map (u: u.name) ghostList);
  };

  # ── Nothing else on disk ──────────────────────────────────────────────────
  # /tmp in RAM for everyone; Nix builds keep using the disk
  boot.tmp.useTmpfs = true;

  # Logs only in RAM (gone after reboot) – they would include these accounts' app output
  services.journald.settings.Journal.Storage = "volatile";

  # A crashing app would otherwise dump its memory to /var/lib/systemd/coredump
  systemd.coredump.settings.Coredump.Storage = "none";

  # ── Random MAC address ────────────────────────────────────────────────────
  # Whole machine (the network card is shared by every account): a new MAC on every
  # connection. Only visible on the local network; it never reaches the internet.
  networking.networkmanager = {
    wifi.macAddress = "random";
    ethernet.macAddress = "random";
  };
}
