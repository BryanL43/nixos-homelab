{
  description = "I'm nixxing it homelab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
  };

  outputs = {
    self,
    nixpkgs,
    ...
  }: {
    nixosConfigurations = {
      supernode-dev = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";

        specialArgs = {
          nixPath = ./nix;
        };

        modules = [
          ./nix/hosts/supernode-dev
        ];
      };
    };
  };
}
