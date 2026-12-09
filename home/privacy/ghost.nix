{ pkgs, ... }:
let
  # Verifies the protections of system/privacy/ghost.nix from inside the account
  ghost-check = pkgs.writeShellApplication {
    name = "ghost-check";
    runtimeInputs = with pkgs; [ curl iproute2 util-linux coreutils gnugrep iputils ];
    text = ''
      pass=0 fail=0
      ok()  { echo "  ✅ $1"; pass=$((pass + 1)); }
      bad() { echo "  ❌ $1"; fail=$((fail + 1)); }

      echo "Tor"
      if curl -s -m 60 https://check.torproject.org/api/ip | grep -q '"IsTor":true'; then
        ok "traffic leaves through Tor"
      else
        bad "check.torproject.org does not see Tor (Tor still starting? try again in a minute)"
      fi
      if getent hosts check.torproject.org >/dev/null; then
        ok "DNS resolves (through Tor)"
      else
        bad "DNS does not resolve"
      fi
      if [ -x /run/nscd ]; then
        bad "system resolver (nscd) is reachable: DNS could bypass Tor"
      else
        ok "system resolver locked out"
      fi

      echo "Kill switch (all of these must be blocked)"
      if ping -c 1 -W 3 1.1.1.1 >/dev/null 2>&1; then bad "ping got out"; else ok "ping blocked"; fi
      if curl -s -6 -m 10 https://ipv6.google.com >/dev/null 2>&1; then bad "IPv6 got out"; else ok "IPv6 blocked"; fi
      if timeout 5 bash -c 'echo > /dev/udp/1.1.1.1/443' 2>/dev/null; then bad "UDP got out"; else ok "UDP blocked"; fi

      echo "Storage"
      if [ "$(findmnt -n -o FSTYPE --target "$HOME")" = tmpfs ]; then
        ok "home is in RAM (wiped at logout)"
      else
        bad "home is NOT in RAM"
      fi
      if [ "$(findmnt -n -o FSTYPE --target /tmp)" = tmpfs ]; then ok "/tmp is in RAM"; else bad "/tmp is on disk"; fi
      if ( : > /var/tmp/.ghost-check ) 2>/dev/null; then
        rm -f /var/tmp/.ghost-check
        bad "/var/tmp (disk) is writable"
      else
        ok "/var/tmp (disk) not writable"
      fi
      if [ -z "$(swapon --noheadings 2>/dev/null)" ]; then ok "no swap"; else bad "swap is on: RAM can end up on disk"; fi

      echo "MAC address"
      for dev in /sys/class/net/*; do
        dev=''${dev##*/}
        [ "$dev" = lo ] && continue
        [ -e "/sys/class/net/$dev/device" ] || continue
        [ "$(cat "/sys/class/net/$dev/operstate")" = up ] || continue
        if ip link show "$dev" | grep -q permaddr; then
          ok "$dev uses a fake MAC"
        else
          bad "$dev uses its real MAC"
        fi
      done

      echo
      echo "$pass passed, $fail failed"
      [ "$fail" -eq 0 ]
    '';
  };
in
{
  home.packages = [ ghost-check ];
}
