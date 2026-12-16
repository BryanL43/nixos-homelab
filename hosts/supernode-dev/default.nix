# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports = [ ./hardware-configuration.nix ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Configure hostname, network management, & firewall.
  networking = {
    hostName = "supernode-dev";
    networkmanager.enable = false;
    useDHCP = false;
    nftables.enable = true;
    firewall.enable = true;
  };

  # Manage uplink via systemd-networkd using DHCPv4 & MAC identification.
  systemd.network = {
    enable = true;
    networks."10-uplink" = {
      matchConfig.Name = "ens18";
      networkConfig.DHCP = "ipv4";
      dhcpV4Config.ClientIdentifier = "mac";
    };
  };

  # Set system timezone & default locale.
  time.timeZone = "America/Los_Angeles";
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable modern Nix commands & flake support.
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # Enable external binary compatibility.
  programs.nix-ld.enable = true;

  # Create an administrative user with sudo privileges.
  users.users.admin = {
    isNormalUser = true;
    description = "System Administrator";
    extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
  };

  # Enable SSH access with password authentication & restrict root login.
  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
    };
  };

  # Enable QEMU guest agent for hypervisor integration.
  services.qemuGuest.enable = true;

  # Install essential administration, networking, & diagnostic utilities.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    git
    vim
    curl
    wget
    htop
    tmux
    tree
    pciutils
    ethtool
    iproute2
    jq
  ];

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
