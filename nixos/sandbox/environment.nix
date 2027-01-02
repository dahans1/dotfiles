# The environment variables that every agent gets. An agent's `env` in agents.nix wins.
{
  config,
  lib,
  pkgs,
  hm,
  paths,
  cacheDir,
}:
let
  inherit (hm) home;
in
lib.genAttrs [
  "COLORTERM"
  "LANG"
  "TERM_PROGRAM"
  "TMUX_PANE"
  "WSL_DISTRO_NAME"
  "ZED_TERM"
] (name: "\${${name}:-}")
// {
  inherit (home.sessionVariables)
    DOTNET_ROOT
    EDITOR
    PLAYWRIGHT_BROWSERS_PATH
    LOCALE_ARCHIVE_2_27
    ;
  XDG_CACHE_HOME = cacheDir;
  NUGET_PACKAGES = "${cacheDir}/nuget";
  npm_config_cache = "${cacheDir}/npm";
  MISE_GLOBAL_CONFIG_FILE = "${paths.miseConfig}/config.toml";
  NIX_LD = pkgs.stdenv.cc.bintools.dynamicLinker;
  NIX_LD_LIBRARY_PATH = lib.makeLibraryPath config.programs.nix-ld.libraries;
  # There is no DNS inside, so Node scripts need the proxy too.
  NODE_USE_ENV_PROXY = "1";
  FONTCONFIG_FILE = pkgs.makeFontsConf {
    fontDirectories = [
      pkgs.dejavu_fonts
      "${home.path}/share/fonts"
    ];
  };
  LOCALE_ARCHIVE = "${config.i18n.glibcLocales}/lib/locale/locale-archive";
  TZ = "\${TZ:-${config.time.timeZone}}";
  TZDIR = "${pkgs.tzdata}/share/zoneinfo";

  # There are no SSH keys, so GitHub uses HTTPS. The count replaces the
  # library's own, so repeat its entry 0.
  GIT_CONFIG_COUNT = "3";
  GIT_CONFIG_KEY_0 = "user.useConfigOnly";
  GIT_CONFIG_VALUE_0 = "true";
  GIT_CONFIG_KEY_1 = "url.https://github.com/.insteadOf";
  GIT_CONFIG_VALUE_1 = "git@github.com:";
  GIT_CONFIG_KEY_2 = "url.https://github.com/.insteadOf";
  GIT_CONFIG_VALUE_2 = "ssh://git@github.com/";
}
