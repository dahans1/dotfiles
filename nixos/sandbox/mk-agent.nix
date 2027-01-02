{
  config,
  hm,
  lib,
  pkgs,
  pkgsUnstable,
  state,
}:
command:
{
  pkg,
  secrets,
  connectPorts ? [ ],
  env ? { },
  roDirs ? [ ],
  rwDirs ? [ ],
}:
let
  inherit (hm) xdg;
  view = import ./filesystem.nix { inherit hm state; } command { inherit roDirs rwDirs; };
  environment = import ./environment.nix {
    inherit
      config
      hm
      lib
      pkgs
      state
      ;
  } command { inherit env secrets; };

  profile = pkgs.writeText "${command}-nono.json" (
    builtins.toJSON {
      extends = "default";
      meta.name = command;
      groups.include = [
        "nix_runtime"
        "git_config"
      ];
      workdir.access = "readwrite";
      inherit (view) filesystem;
      linux.isolate = {
        mounts = true;
        inherit (view) extra_masks;
      }
      # PiRC needs the host's loopback when enabled.
      // lib.optionalAttrs (connectPorts == [ ]) {
        network = true;
        loopback = true;
      };
      network = {
        allow_domain = [ "*" ];
        deny_domain = [
          "localhost"
          "*.localhost"
          "127.*.*.*"
          "0.0.0.0"
          "::1"
        ];
        connect_port = connectPorts;
      };
      inherit environment;
    }
  );
in
pkgs.writeShellApplication {
  name = command;
  runtimeEnv.NONO_NO_UPDATE_CHECK = "1";
  text = ''
    if [ "''${__VARLOCK_PROXY_CHILD-}" != 1 ]; then
      # A plain `varlock run` would put real values in it.
      unset __VARLOCK_ENV
      project=(--inject vars)
      [ ! -f .env.schema ] || project=(--path ./)
      # Do not use the mise shim. The global mise config links into a checkout that
      # an agent can edit.
      exec ${pkgs.nodejs_26}/bin/node ${xdg.dataHome}/mise/installs/npm-varlock/global/node_modules/varlock/bin/cli.js \
        proxy run --new --path ${xdg.configHome}/varlock/agents/${command}/ "''${project[@]}" -- "$0" "$@"
    fi
    [ -z "''${__VARLOCK_ENV-}" ] || export _VARLOCK_USE_INJECTED_ENV=1
    exec ${lib.getExe pkgsUnstable.nono} run --silent --upstream-proxy "''${HTTPS_PROXY#http://}" \
      --read-file "$SSL_CERT_FILE" --read-file "$NODE_EXTRA_CA_CERTS" \
      --profile ${profile} --allow-cwd -- ${lib.getExe pkg} "$@"
  '';
}
