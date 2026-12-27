{
  description = "The Laravel CLI for NixOS";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

  outputs =
    { self, nixpkgs }:
    let
      forAllSystems = nixpkgs.lib.genAttrs [
        "x86_64-linux"
        "aarch64-linux"
      ];
    in
    {
      packages = forAllSystems (system: rec {
        laravel-cli = nixpkgs.legacyPackages.${system}.callPackage ./package.nix { };
        default = laravel-cli;
      });

      checks = forAllSystems (system: {
        inherit (self.packages.${system}) laravel-cli;
      });

      overlays.default = final: _prev: {
        laravel-cli = final.callPackage ./package.nix { };
      };

      nixosModules.default = ./module.nix;
    };
}
