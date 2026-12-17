{ config, lib, ... }:

let
  # Reference the host-specific networking configuration.
  cfg = config.server.networking;
in
{
  # Define reusable declarative networking options.
  options.server.networking = {
    interface = lib.mkOption {
      type = lib.types.str;
      description = "Primary network interface";
    };

    dhcp = lib.mkEnableOption "DHCPv4 on the management uplink";
  };

  config = {
    # Disable NetworkManager & automatic DHCP in favor of systemd-networkd.
    networking = {
      networkmanager.enable = false;
      useDHCP = false;
    };

    # Manage network interfaces through systemd-networkd.
    systemd.network = {
      enable = true;

      # Configure the primary uplink with optional DHCPv4 & MAC identification.
      networks."10-uplink" = {
        matchConfig.Name = cfg.interface;
        networkConfig.DHCP = if cfg.dhcp then "ipv4" else "no";
        dhcpV4Config.ClientIdentifier = "mac";
      };
    };
  };
}
