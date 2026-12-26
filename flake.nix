{
  description = "Magi NixOS guests";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  outputs =
    { nixpkgs, ... }:
    {
      nixosConfigurations = nixpkgs.lib.genAttrs [ "gateway" "core" ] (
        hostName:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [ ./melchor/hosts/${hostName}/configuration.nix ];
        }
      );
    };
}
