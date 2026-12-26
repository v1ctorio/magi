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

  # Tier 2 on Nix: update the lock deliberately and test on Play.
  inputs.hermes-agent.url = "github:NousResearch/hermes-agent";

  outputs =
    { nixpkgs, disko, impermanence, agenix, hermes-agent, ... }:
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

      nixosConfigurations = nixpkgs.lib.genAttrs [ "gateway" "core" "play" ] (
        hostName:
        nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";
          specialArgs = { inherit hermes-agent; };
          modules = [
            disko.nixosModules.disko
            impermanence.nixosModules.impermanence
            agenix.nixosModules.default
            ./melchor/hosts/common.nix
            ./melchor/hosts/${hostName}/configuration.nix
          ];
        }
      );
    };
}
