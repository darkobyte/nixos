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
}
