{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.pirc;
  stateDir = "/var/lib/pirc";
  localhost = "127.0.0.1";
  relayAddress = "${localhost}:${toString cfg.relayPort}";
  relayUrl = "ws://${relayAddress}";

  # Renovate can only update a checksum that has its own version next to it.
  release =
    tag: sha256: assetFor:
    let
      asset = assetFor (lib.removePrefix "v" tag);
    in
    pkgs.srcOnly {
      name = asset;
      stdenv = pkgs.stdenvNoCC;
      src = pkgs.fetchurl {
        url = "https://github.com/pirc-dev/pirc/releases/download/${tag}/${asset}.tar.gz";
        inherit sha256;
      };
    };
  relayFiles = release "v0.7.0" "a45f8d74806ea690de7078d6ca2841ac451a38befa7eb270bd6b2f1e95df1c2b" (
    version: "pirc-relay-${version}-linux-amd64"
  );
  webFiles = release "v0.7.0" "89923c64db2766687350b20937b20e4e5b96d20b41e883e5c6d0e37a003c6128" (
    version: "pirc-web-${version}"
  );

  # The services and the terminal run the same commands with the same settings.
  relay = pkgs.writeShellApplication {
    name = "pirc-relay";
    runtimeEnv = {
      PIRC_RELAY_DATA_DIR = "${stateDir}/relay";
      PIRC_RELAY_LISTEN = relayAddress;
      PIRC_RELAY_PLAINTEXT = "true";
    };
    text = ''exec ${relayFiles}/pirc-relay "$@"'';
  };
  web = pkgs.writeShellApplication {
    name = "pirc-web";
    runtimeEnv = {
      PIRC_WEB_DIR = "${stateDir}/web";
      PIRC_WEB_LISTEN = "${localhost}:7402";
      PIRC_WEB_ORIGIN = "https://${cfg.hostname}";
      PIRC_WEB_PLAINTEXT = "true";
      PIRC_WEB_TRUSTED_PROXIES = localhost;
    };
    text = ''exec ${lib.getExe pkgs.nodejs_24} ${webFiles}/pirc-web.mjs "$@"'';
  };

  serviceConfig = {
    Restart = "on-failure";
    RestartSec = 5;
    User = "pirc";
    StateDirectory = baseNameOf stateDir;
    StateDirectoryMode = "0700";
    # Windows drives are writable by every user in WSL.
    ProtectSystem = "strict";
    ProtectHome = true;
    PrivateTmp = true;
    NoNewPrivileges = true;
  };
in
{
  options.services.pirc = {
    enable = lib.mkEnableOption "PiRC, which controls Pi sessions from a browser";
    relayPort = lib.mkOption {
      type = lib.types.port;
      default = 8443;
      readOnly = true;
      description = "Loopback port for the PiRC relay.";
    };
    hostname = lib.mkOption {
      type = lib.types.str;
      example = "machine.tailnet.ts.net";
      description = "Name that browsers open the web app with. Passkeys only work for this name.";
    };
  };

  config = lib.mkIf cfg.enable {
    users = {
      users.pirc = {
        isSystemUser = true;
        group = "pirc";
      };
      groups.pirc = { };
    };

    systemd.services = {
      pirc-relay = {
        wantedBy = [ "multi-user.target" ];
        serviceConfig = serviceConfig // {
          ExecStart = "${lib.getExe relay} serve";
          # Ready once it answers, so the web app can register right away.
          ExecStartPost = "${lib.getExe pkgs.curl} --silent --fail --retry 10 --retry-connrefused --retry-delay 1 http://${relayAddress}/healthz";
        };
      };
      pirc-web = {
        wantedBy = [ "multi-user.target" ];
        after = [ "pirc-relay.service" ];
        # Register the web app with the relay on its first start.
        preStart = ''
          if [ ! -e ${stateDir}/web/web.json ]; then
            token=$(${lib.getExe relay} add-client --url "" --label web)
            ${lib.getExe web} enrol ${relayUrl} "$token"
          fi
        '';
        serviceConfig = serviceConfig // {
          ExecStart = "${lib.getExe web} serve";
        };
      };
    };

    environment = {
      systemPackages = [
        relay
        web
      ];
      sessionVariables = {
        # Pi sessions connect here and wait for approval in the web app.
        PIRC_RELAY = relayUrl;
        # PiRC's background helper crashes Pi when the user service manager is
        # down. Without it, each session connects by itself.
        PIRC_PIRCD = "0";
      };
    };
  };
}
