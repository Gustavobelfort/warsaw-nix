{
  description = "NixOS module for Warsaw (Guardião) — Brazilian banking security daemon by Diebold Nixdorf";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    { flake-parts, self, ... }@inputs:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" ];

      perSystem =
        { system, self', ... }:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
          };
        in
        {
          _module.args.pkgs = pkgs;

          packages.warsaw = pkgs.callPackage ./package.nix { };
          packages.default = self'.packages.warsaw;

          checks = import ./checks.nix {
            inherit pkgs;
            inherit (inputs) nixpkgs;
            self = inputs.self;
          };
        };

      flake = {
        overlays.default = final: _prev: {
          warsaw = final.callPackage ./package.nix { };
        };
        nixosModules.warsaw = import ./modules/nixos.nix self;
        nixosModules.default = self.nixosModules.warsaw;
        homeManagerModules.warsaw = import ./modules/home-manager.nix;
        homeManagerModules.default = self.homeManagerModules.warsaw;
        flakeModules.default = import ./modules/flake-module.nix self;
      };
    };
}
