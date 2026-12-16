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

  # Twingate zero-trust VPN client (daemon + `twingate` CLI); run `sudo twingate setup` once
  services.twingate.enable = true;
}
