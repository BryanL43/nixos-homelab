{ config, lib, ... }:

{
  options.server.development.enable =
    lib.mkEnableOption "Development environment and compatibility services";

  config = lib.mkIf config.server.development.enable {
    # Enable VS Code Remote SSH & external binary compatibility.
    programs.nix-ld.enable = true;

    # Enable QEMU guest agent for Proxmox hypervisor integration.
    services.qemuGuest.enable = true;
  };
}
