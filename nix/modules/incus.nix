{ config, lib, pkgs, ... }:

let
  cfg = config.server.incus;
in
{
  options.server.incus = {
    enable = lib.mkEnableOption "Incus virtualization";
  };

  config = lib.mkIf cfg.enable {
    # Install Incus migration utilities and virtual disk image tools.
    environment.systemPackages = [
      pkgs.incus
      pkgs.qemu
    ];

    networking.firewall.interfaces.incusbr0 = {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [ 53 67 ];
    };

    virtualisation.incus = {
      enable = true;

      preseed = {
        networks = [
          {
            name = "incusbr0";
            type = "bridge";
            config = {
              "ipv4.address" = "10.250.2.1/24";
              "ipv4.nat" = "true";
              "ipv4.dhcp" = "true";
              "ipv6.address" = "none";
            };
          }
        ];

        storage_pools = [
          {
            name = "default";
            driver = "dir";
          }
        ];

        profiles = [
          {
            name = "default";
            devices = {
              eth0 = {
                type = "nic";
                network = "incusbr0";
                name = "eth0";
              };
              root = {
                type = "disk";
                pool = "default";
                path = "/";
              };
            };
          }
        ];
      };
    };
  };
}
