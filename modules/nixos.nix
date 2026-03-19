# Warsaw — banking security daemon.
# Runs natively (no FHS env / bwrap) — Warsaw has anti-sandbox detection.
# On each boot the activation script recreates /usr/local/{bin,lib}/warsaw as
# symlinks into the nix store and points /usr/local/etc/warsaw at the mutable
# state in /var/lib/warsaw.
self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.warsaw;
in
{
  options.services.warsaw = {
    enable = lib.mkEnableOption "Warsaw/Guardião banking security daemon";
    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.system}.warsaw;
      defaultText = lib.literalExpression "warsaw-nix.packages.\${system}.warsaw";
      description = "The warsaw package to use.";
    };
  };

  config = lib.mkIf cfg.enable {
    system.activationScripts.warsaw = lib.stringAfter [ "var" ] ''
      # Seed mutable config (persisted in /var/lib/warsaw)
      mkdir -p /var/lib/warsaw
      for f in ${cfg.package}/warsaw/etc/*; do
        name=$(basename "$f")
        [ ! -e "/var/lib/warsaw/$name" ] && cp "$f" "/var/lib/warsaw/$name"
      done
      chmod -R u+w /var/lib/warsaw

      # Recreate /usr/local/warsaw on the (possibly ephemeral) root
      rm -rf /usr/local/bin/warsaw /usr/local/lib/warsaw /usr/local/etc/warsaw
      mkdir -p /usr/local/bin/warsaw /usr/local/lib/warsaw /usr/local/etc
      ln -sf ${cfg.package}/warsaw/bin/* /usr/local/bin/warsaw/
      ln -sf ${cfg.package}/warsaw/lib/* /usr/local/lib/warsaw/
      ln -sfn /var/lib/warsaw /usr/local/etc/warsaw
    '';

    systemd.services.warsaw = {
      description = "Warsaw - Diebold Nixdorf security module";
      after = [
        "multi-user.target"
        "dbus.service"
      ];
      wantedBy = [ "multi-user.target" ];
      serviceConfig = {
        Type = "forking";
        ExecStart = "/usr/local/bin/warsaw/core";
        PIDFile = "/run/core.pid";
        Restart = "always";
        RestartSec = 5;
      };
      environment.LD_LIBRARY_PATH = lib.makeLibraryPath (
        with pkgs;
        [
          dbus.lib
          gcc-unwrapped.lib
          nss.out
          nspr.out
          at-spi2-atk
          libxcursor
          libxft
        ]
      );
    };

    fonts.packages = [ cfg.package ];
  };
}
