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
      packages.x86_64-linux.gateway = nixosConfigurations.gateway.config.system.build.diskoImages;

      nixosConfigurations = nixpkgs.lib.genAttrs [ "gateway" "core" ] (
        hostName:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ ./melchor/hosts/${hostName}/configuration.nix ]
            ++ nixpkgs.lib.optionals (hostName == "gateway") [
              disko.nixosModules.disko
              impermanence.nixosModules.impermanence
            ];
        }
      );
    };
}
