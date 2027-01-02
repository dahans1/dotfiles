{
  config,
  hm,
  lib,
  pkgs,
  state,
}:
command: env:
let
  inherit (hm) home;
  cache = "${state command}/cache";
in
{
  allow_vars =
    lib.attrNames (
      config.environment.variables
      // config.environment.profileRelativeSessionVariables
      // home.sessionVariables
    )
    ++ [
      "HOME"
      "USER"
      "LOGNAME"
      "SHELL"
      "NIX_PROFILES"
      "NIX_USER_PROFILE_DIR"
      # Without this, a new zsh resets PATH.
      "__NIXOS_SET_ENVIRONMENT_DONE"
      "LC_*"
      "TERM"
      "TERM_PROGRAM"
      "COLORTERM"
      "WSL_DISTRO_NAME"
      "ZED_TERM"
    ];
  set_vars = {
    # .NET otherwise opens its mutex files in ~/.dotnet. nono gives each session a private /tmp.
    XDG_RUNTIME_DIR = "/tmp";
    XDG_CACHE_HOME = cache;
    CHROME_CONFIG_HOME = "${cache}/chrome";
    NUGET_PACKAGES = "${cache}/nuget";
    NUGET_HTTP_CACHE_PATH = "${cache}/nuget-http";
    npm_config_cache = "${cache}/npm";
    BUN_INSTALL_CACHE_DIR = "${cache}/bun";
    DOTNET_CLI_HOME = "${state command}/dotnet";
    MISE_STATE_DIR = "${state command}/mise";
    MISE_GLOBAL_CONFIG_FILE = "${home.homeDirectory}/.dotfiles/home/.config/mise/config.toml";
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
