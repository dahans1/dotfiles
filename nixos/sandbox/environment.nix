{
  config,
  hm,
  lib,
  pkgs,
  state,
}:
command:
{ env, secrets }:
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
    ++ secrets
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
      "__VARLOCK_ENV"
      "_VARLOCK_USE_INJECTED_ENV"
      "NODE_EXTRA_CA_CERTS"
      "SSL_CERT_FILE"
      "REQUESTS_CA_BUNDLE"
      "CURL_CA_BUNDLE"
      "GIT_SSL_CAINFO"
      "CARGO_HTTP_CAINFO"
      "DENO_CERT"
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
        # Git first connects without the proxy's password, and nono then drops the connection.
        http.proxyAuthMethod = "basic";
        url."https://github.com/".insteadOf = [
          "git@github.com:"
          "ssh://git@github.com/"
        ];
      }
    );
  }
  // env;
}
