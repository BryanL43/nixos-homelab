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

    vlan40.enable = lib.mkEnableOption "VLAN 40 virtual machine network";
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

      # Define VLAN 40 and its dedicated Layer 2 bridge.
      netdevs = lib.mkIf cfg.vlan40.enable {
        "40-vlan40" = {
          netdevConfig = {
            Name = "vlan40";
            Kind = "vlan";
          };
          vlanConfig.Id = 40;
        };

        "40-br40" = {
          netdevConfig = {
            Name = "br40";
            Kind = "bridge";
          };
        };
      };

      networks = {
        # Configure the primary management uplink.
        "10-uplink" = {
          matchConfig.Name = cfg.interface;
          networkConfig.DHCP = if cfg.dhcp then "ipv4" else "no";
          dhcpV4Config.ClientIdentifier = "mac";
          address = cfg.addresses;
          gateway = cfg.gateways;
          dns = cfg.dns;
          vlan = lib.optional cfg.vlan40.enable "vlan40";
        };
      } // lib.optionalAttrs cfg.vlan40.enable {
        # Attach VLAN 40 to the virtual machine bridge.
        "40-vlan40" = {
          matchConfig.Name = "vlan40";
          networkConfig = {
            Bridge = "br40";
            DHCP = "no";
            LinkLocalAddressing = "no";
            IPv6AcceptRA = false;
          };
          linkConfig.RequiredForOnline = "no";
        };

        # Keep the bridge unnumbered.
        "40-br40" = {
          matchConfig.Name = "br40";
          networkConfig = {
            DHCP = "no";
            LinkLocalAddressing = "no";
            IPv6AcceptRA = false;
            ConfigureWithoutCarrier = true;
          };
          linkConfig.RequiredForOnline = "no";
        };
      };
    };
  };
}
