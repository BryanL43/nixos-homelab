{
  description = "I'm nixxing it homelab";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, lanzaboote, ... }: let
    system = "x86_64-linux";

    specialArgs = {
      nixPath = ./nix;
      inherit lanzaboote;
    };
  in {
    nixosConfigurations = {
      supernode-dev = nixpkgs.lib.nixosSystem {
        inherit system specialArgs;

        modules = [
          ./nix/hosts/supernode-dev
        ];
      };

      node-02 = nixpkgs.lib.nixosSystem {
        inherit system specialArgs;

        modules = [
          ./nix/hosts/node-02
        ];
      };
    };
  };
}
