# The sandbox that every agent gets. agents.nix adds to it.
{
  config,
  hm,
  lib,
  pkgs,
  sandbox,
  state,
}:
command:
{
  pkg,
  injectedCredentials,
  allowedHostPorts ? [ ],
  env ? { },
  roDirs ? [ ],
  rwDirs ? [ ],
}:
let
  inherit (hm) home xdg;
  dotfiles = "${home.homeDirectory}/.dotfiles/home";
  mise = "${xdg.dataHome}/mise";
  cache = "${state command}/cache";
in
sandbox.mkSandbox {
  inherit pkg injectedCredentials allowedHostPorts;
  binName = command;
  outName = command;
  allowedPackages = [
    pkg
    home.path
    (pkgs.linkFarm "mise-shims" { bin = "${mise}/shims"; })
  ]
  ++ config.environment.corePackages
  ++ config.environment.defaultPackages
  ++ sandbox.commonTools;

  rwDirs = [ (state command) ] ++ rwDirs;
  roDirs = [
    mise
    # ~/.config/mise can hold tokens too, so agents get only the folder in the checkout.
    "${dotfiles}/.config/mise"
    # The system's variables point into these.
    "/run/current-system/sw"
    "/etc/fonts"
    "${xdg.configHome}/fontconfig"
    "/etc/zoneinfo"
    # nix-ld, which runs the mise tools that are not built for Nix.
    "/lib64"
  ]
  ++ roDirs;
  roFiles = [
    "${xdg.configHome}/git/config"
    "${xdg.configHome}/varlock/agents/.env.schema"
    "${dotfiles}/.gitconfig"
    "${home.homeDirectory}/.gitconfig"
    "/etc/localtime"
    "/etc/nix/nix.conf"
  ];
  # The sandbox already sees the whole store, and this scan slows every start.
  symlinkScanExcludes = [ "/run/current-system/sw" ];
  maskedFiles = [
    "$PWD/**/.env"
    "$PWD/**/.env.*"
    "!$PWD/**/.env.example"
    "!$PWD/**/.env.schema"
  ];

  allowedDomains."*" = "*";
  allowUnixSockets = true;
  allowNix = true;
  allowHeadlessBrowsers = [ "chromium" ];

  env =
    config.environment.sessionVariables
    // home.sessionVariables
    # Only the terminal knows these. Extensions use them to find tmux and Zed.
    // lib.genAttrs [ "COLORTERM" "TERM_PROGRAM" "TMUX_PANE" "WSL_DISTRO_NAME" "ZED_TERM" ] (
      name: "\${${name}:-}"
    )
    // {
      XDG_CACHE_HOME = cache;
      NUGET_PACKAGES = "${cache}/nuget";
      npm_config_cache = "${cache}/npm";
      MISE_GLOBAL_CONFIG_FILE = "${dotfiles}/.config/mise/config.toml";
      # There is no DNS inside, so Node scripts need the proxy too.
      NODE_USE_ENV_PROXY = "1";
      # There are no SSH keys, so GitHub uses HTTPS.
      GIT_CONFIG_SYSTEM = pkgs.writeText "gitconfig" (
        lib.generators.toGitINI {
          url."https://github.com/".insteadOf = [
            "git@github.com:"
            "ssh://git@github.com/"
          ];
        }
      );
    }
    // env;
}
