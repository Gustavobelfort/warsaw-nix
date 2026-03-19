# Eval checks — verify modules evaluate without errors.
{
  pkgs,
  self,
  nixpkgs,
}:
let
  evalNixos = nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      self.nixosModules.warsaw
      {
        nixpkgs.config.allowUnfree = true;
        services.warsaw.enable = true;
        boot.loader.grub.device = "nodev";
        fileSystems."/".device = "nodev";
        system.stateVersion = "24.11";
      }
    ];
  };
in
{
  nixos-module-eval = pkgs.runCommand "warsaw-nixos-module-eval" { } ''
    test "${evalNixos.config.systemd.services.warsaw.serviceConfig.ExecStart}" = "/usr/local/bin/warsaw/core"
    touch $out
  '';

  package-build = self.packages.${pkgs.system}.warsaw;
}
