# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ nixPath, ... }:

{
  imports = [
    ./hardware-configuration.nix
    (nixPath + "/modules")
  ];

  # Enable Secure Boot for this physical node.
  server.secureBoot.enable = true;

  # Host identity.
  networking.hostName = "node-02";

  # Configure the primary network uplink & enable DHCPv4 address allocation.
  server.networking = {
    interface = "enp1s0";
    dhcp = false;
    addresses = [ "192.168.10.12/24" ];
    gateways = [ "192.168.10.1" ];
    dns = [ "1.1.1.1" "9.9.9.9" ];

    vlan40.enable = true;
  };

  # Enable development environment features.
  server.development.enable = false;

  # Enable Incus virtualization.
  server.incus.enable = true;

  # Allocate an 8 GiB disk-backed swap file to supplement physical RAM.
  swapDevices = [{
    device = "/var/lib/swapfile";
    size = 8 * 1024;
  }];

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
}
