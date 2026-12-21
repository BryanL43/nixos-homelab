{ config, lib, pkgs, lanzaboote, ... }:

{
  # Register the external Lanzaboote module.
  imports = [
    lanzaboote.nixosModules.lanzaboote
  ];

  # Define a host-specific Secure Boot toggle, disabled by default.
  options.server.secureBoot = {
    enable = lib.mkEnableOption "Secure Boot using Lanzaboote";
  };

  # Apply Secure Boot settings only when explicitly enabled.
  config = lib.mkIf config.server.secureBoot.enable {
    boot.loader = {
      # Replace the standard systemd-boot installer with Lanzaboote.
      systemd-boot.enable = lib.mkForce false;

      # Prevent conflicting bootloader installations.
      grub.enable = false;

      # Allow modification of UEFI firmware boot entries.
      efi.canTouchEfiVariables = true;
    };

    boot.lanzaboote = {
      enable = true;

      # Reference the node's local Secure Boot signing keys.
      pkiBundle = "/var/lib/sbctl";

      # Retain five bootable system generations.
      configurationLimit = 5;
    };

    # Install Secure Boot key management and verification utilities.
    environment.systemPackages = [ pkgs.sbctl ];
  };
}
