{
  description = "Magi NixOS guests";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  inputs.disko = {
    url = "github:nix-community/disko";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  inputs.impermanence.url = "github:nix-community/impermanence";
  inputs.impermanence.inputs.nixpkgs.follows = "nixpkgs";

  outputs =
    { nixpkgs, disko, impermanence, ... }:
    rec {
      packages.x86_64-linux = nixpkgs.lib.mapAttrs (
        _: host: host.config.system.build.diskoImages
      ) nixosConfigurations;

      nixosConfigurations = nixpkgs.lib.genAttrs [ "gateway" "core" ] (
        hostName:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            ./melchor/hosts/common.nix
            ./melchor/hosts/${hostName}/configuration.nix
          ];
        }
      );
    };
}
