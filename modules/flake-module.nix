# flake-parts module for consumers.
# When a consumer does `imports = [ warsaw-nix.flakeModules.default ]`,
# this makes the warsaw NixOS/HM modules and overlay available in their flake.
# Uses per-key assignment to avoid clobbering consumer's own modules.
warsaw-nix:
{ ... }:
{
  flake = {
    nixosModules.warsaw = warsaw-nix.nixosModules.warsaw;
    homeManagerModules.warsaw = warsaw-nix.homeManagerModules.warsaw;
    overlays.warsaw = warsaw-nix.overlays.default;
  };
}
