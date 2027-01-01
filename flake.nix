{
  description = "Magi NixOS guests";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";

  inputs.disko = {
    url = "github:nix-community/disko";
    inputs.nixpkgs.follows = "nixpkgs";
  };
  inputs.impermanence.url = "github:nix-community/impermanence";
  inputs.impermanence.inputs.nixpkgs.follows = "nixpkgs";

  inputs.agenix.url = "github:ryantm/agenix";
  inputs.agenix.inputs.nixpkgs.follows = "nixpkgs";

  inputs.lock.url = "git+https://github.com/v1ctorio/magi-lock.git";

  outputs =
    { nixpkgs, disko, impermanence, agenix, lock, ... }:
    {
      devShells = nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (
        system:
        let
          pkgs = import nixpkgs { inherit system; config.allowUnfree = true; };
        in
        {
          default = pkgs.mkShellNoCC {
            packages = with pkgs; [
              just terraform nixos-anywhere nixos-rebuild-ng
              (octodns.withProviders (_: [ octodns-providers.cloudflare ]))
            ];
          };
        }
      );

      nixosConfigurations = nixpkgs.lib.genAttrs [ "gateway" "core" ] (
        hostName:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            agenix.nixosModules.default
            ./melchor/hosts/common.nix
            ./melchor/hosts/${hostName}/configuration.nix
            (lock.nixosModules.${hostName} or { })
          ];
        }
      );
    };
}
