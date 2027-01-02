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
  credentials,
  connectPorts ? [ ],
  env ? { },
  roDirs ? [ ],
  rwDirs ? [ ],
}:
let
  view = import ./filesystem.nix { inherit hm state; } command { inherit roDirs rwDirs; };
  routes = import ./credentials.nix { inherit hm lib pkgs; } credentials;
  environment = import ./environment.nix {
    inherit
      config
      hm
      lib
      pkgs
      state
      ;
  } command env;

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
        inherit credentials;
        inherit (routes) custom_credentials;
      };
      inherit (routes) credential_capture;
      inherit environment;
    }
  );
in
pkgs.writeShellApplication {
  name = command;
  runtimeEnv.NONO_NO_UPDATE_CHECK = "1";
  text = ''exec ${lib.getExe pkgsUnstable.nono} run --silent --profile ${profile} --allow-cwd -- ${lib.getExe pkg} "$@"'';
}
