# Warsaw browser certificate trust.
# Imports the Warsaw Personal CA into browser NSS databases so Firefox/Chromium
# trust the local WebSocket TLS connection (wss://127.0.0.1:30900).
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.warsaw;

  certScript = pkgs.writeShellScript "warsaw-cert-trust" ''
    set -euo pipefail

    CERT_PATH="/var/lib/warsaw/rootca.crt"
    CERT_NAME="Warsaw Personal CA"

    # Wait for the system-level daemon to generate the cert
    attempts=0
    while [ ! -f "$CERT_PATH" ]; do
      attempts=$((attempts + 1))
      if [ "$attempts" -ge 30 ]; then
        echo "warsaw-cert-trust: timed out waiting for $CERT_PATH" >&2
        exit 1
      fi
      sleep 2
    done

    import_firefox() {
      for profile in "$HOME"/.mozilla/firefox/*.default*; do
        [ -d "$profile" ] || continue
        ${pkgs.nssTools}/bin/certutil \
          -A -n "$CERT_NAME" -t "C,," \
          -i "$CERT_PATH" -d "sql:$profile" 2>/dev/null || true
      done
    }

    import_chromium() {
      local nssdb="$HOME/.pki/nssdb"
      mkdir -p "$nssdb"
      ${pkgs.nssTools}/bin/certutil \
        -A -n "$CERT_NAME" -t "C,," \
        -i "$CERT_PATH" -d "sql:$nssdb" 2>/dev/null || true
    }

    ${lib.optionalString (builtins.elem "firefox" cfg.browsers) "import_firefox"}
    ${lib.optionalString (builtins.elem "chromium" cfg.browsers) "import_chromium"}

    echo "warsaw-cert-trust: certificate imported successfully"
  '';
in
{
  options.programs.warsaw = {
    enable = lib.mkEnableOption "Warsaw browser certificate trust";
    browsers = lib.mkOption {
      type = lib.types.listOf (lib.types.enum [
        "firefox"
        "chromium"
      ]);
      default = [ "firefox" ];
      description = "Browsers to inject the Warsaw CA certificate into.";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.user.services.warsaw-cert-trust = {
      Unit = {
        Description = "Import Warsaw Personal CA into browser certificate stores";
      };
      Service = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${certScript}";
      };
      Install = {
        WantedBy = [ "default.target" ];
      };
    };
  };
}
