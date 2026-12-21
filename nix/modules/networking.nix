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

    addresses = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Static addresses in CIDR notation";
    };

    gateways = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "Default gateways";
    };

    dns = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
      description = "DNS servers";
    };
  };

  config = {
    # Disable NetworkManager & automatic DHCP in favor of systemd-networkd.
    networking = {
      networkmanager.enable = false;
      useDHCP = false;

      # Enable nftables as the host firewall backend.
      nftables.enable = true;
      firewall.enable = true;
    };

    # Enable systemd-resolved for DNS resolution & caching.
    services.resolved.enable = true;

    # Manage network interfaces through systemd-networkd.
    systemd.network = {
      enable = true;

      # Configure the primary uplink with optional DHCPv4 & MAC identification.
      networks."10-uplink" = {
        matchConfig.Name = cfg.interface;
        networkConfig.DHCP = if cfg.dhcp then "ipv4" else "no";
        dhcpV4Config.ClientIdentifier = "mac";
        address = cfg.addresses;
        gateway = cfg.gateways;
        dns = cfg.dns;
      };
    };
  };
}
