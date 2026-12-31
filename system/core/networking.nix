{ pkgs, ... }:
{
  networking = {
    networkmanager = {
      enable = true;
      # Cisco AnyConnect / Secure Client compatible VPN (TU Darmstadt campus VPN)
      plugins = [ pkgs.networkmanager-openconnect ];
    };
    firewall = {
      enable = true;
      allowPing = true;
    };
  };

  # Tailscale mesh VPN (run `sudo tailscale up` once to log in)
  services.tailscale.enable = true;

  # MagicDNS needs systemd-resolved for split DNS; with plain resolvconf it
  # overwrites resolv.conf with 100.100.100.100 and loses the upstream
  # servers, breaking all non-tailnet name resolution.
  services.resolved.enable = true;
}
