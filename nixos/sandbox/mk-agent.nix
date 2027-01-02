# The policy that every agent gets. agents.nix holds what differs between them.
{
  config,
  lib,
  pkgs,
  hm,
  sandbox,
  paths,
}:
command:
{
  pkg,
  injectedCredentials,
  rwDirs ? [ ],
  roDirs ? [ ],
  hostPorts ? [ ],
  env ? { },
}:
let
  inherit (hm) home xdg;
  inherit (xdg) configFile;
  inherit (pkgs.stdenv.cc.bintools) dynamicLinker;
  inherit (paths) dotfilesHome homeRelative;
  # The host's nix-ld path needs only the filename, not a dependency on glibc.
  loaderName = builtins.unsafeDiscardStringContext (baseNameOf dynamicLinker);
  sharedEnv = import ./environment.nix {
    inherit
      config
      lib
      pkgs
      hm
      paths
      ;
    cacheDir = paths.inState command "cache";
  };
in
sandbox.mkSandbox {
  inherit pkg injectedCredentials;
  binName = command;
  outName = command;
  allowedPackages = [
    pkg
    home.path
  ]
  ++ config.environment.corePackages
  ++ config.environment.defaultPackages
  ++ sandbox.commonTools
  ++ [ (pkgs.linkFarm "mise-shims" { bin = paths.miseShims; }) ];

  rwDirs = map (dir: "$HOME/${dir}") ([ (paths.stateDir command) ] ++ rwDirs);
  roDirs = [
    paths.miseConfig
    "$HOME/${homeRelative paths.miseData}"
  ]
  ++ roDirs;
  roFiles = [
    "$HOME/${configFile."git/config".target}"
    "$HOME/${paths.schema}"
    "${dotfilesHome}/.gitconfig"
    "$HOME/.gitconfig"
    "/etc/nix/nix.conf"
    # nix-ld, which runs the mise tools that are not built for Nix.
    "/${pkgs.stdenv.hostPlatform.libDir}/${loaderName}"
  ];
  maskedFiles = [
    "$PWD/**/.env"
    "$PWD/**/.env.*"
    "!$PWD/**/.env.example"
    "!$PWD/**/.env.schema"
  ];

  allowedDomains."*" = "*";
  allowedHostPorts = hostPorts;
  allowUnixSockets = true;
  allowNix = true;
  allowHeadlessBrowsers = [ "chromium" ];

  env = sharedEnv // env;
}
