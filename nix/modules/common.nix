{ pkgs, ... }:

{
  time.timeZone = "America/Los_Angeles";
  i18n.defaultLocale = "en_US.UTF-8";

  # Enable the modern Nix CLI and flake support system-wide.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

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
}
