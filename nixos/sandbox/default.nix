agent-sandbox:
{
  config,
  lib,
  pkgs,
  windowsHome,
  ...
}:
let
  user = config.wsl.defaultUser;
  hm = config.home-manager.users.${user};
  inherit (hm) home xdg;
  inherit (xdg) configFile;
  inherit (config.services) pirc;
  inherit (pkgs.stdenv.cc.bintools) dynamicLinker;
  inherit (config.home-manager.extraSpecialArgs) pkgsUnstable;
  # The host's nix-ld path needs only the filename, not a dependency on glibc.
  loaderName = builtins.unsafeDiscardStringContext (baseNameOf dynamicLinker);
  realPi = pkgsUnstable.pi-coding-agent;
  sandbox = agent-sandbox.lib.${pkgs.stdenv.hostPlatform.system};

  homeRelative = lib.removePrefix "${home.homeDirectory}/";
  dotfilesHome = "$HOME/.dotfiles/home";
  miseConfig = "${dotfilesHome}/.config/mise";
  miseData = "${xdg.dataHome}/mise";
  miseShims = "${miseData}/shims";
  piSchema = configFile."varlock/pi/.env.schema".target;
  pircDir = "${homeRelative xdg.configHome}/pirc";

  # For what Pi's tools keep outside ~/.pi, so that they do not share it with the host.
  stateDir = "${homeRelative xdg.stateHome}/pi-sandbox";
  inState = name: "$HOME/${stateDir}/${name}";
  cacheDir = inState "cache";

  # No stand-in is written out in full, or `varlock scan` would find it in this repo.
  token = name: { prefix, hosts }: {
    inherit hosts;
    placeholder = "${prefix}stand-in-for-pi";
    # Runs in the home folder, so a project's mise config cannot pick the program
    # that reads the tokens. The library cannot take double quotes here.
    secret = "$(cd ~ && PATH=${pkgs.nodejs_26}/bin:$PATH ${homeRelative miseShims}/varlock printenv ${name} --path ${dirOf piSchema}/)";
  };

  pi = sandbox.mkSandbox {
    pkg = realPi;
    binName = "pi";
    outName = "pi";
    # The real Pi comes first, so that Pi does not start its children in a second sandbox.
    allowedPackages = [
      realPi
      home.path
    ]
    ++ config.environment.corePackages
    ++ config.environment.defaultPackages
    ++ sandbox.commonTools
    ++ [ (pkgs.linkFarm "mise-shims" { bin = miseShims; }) ];

    rwDirs = [
      "$HOME/${pircDir}"
      "$HOME/.pi"
      "$HOME/${stateDir}"
    ];
    roDirs = [
      "$HOME/.agents"
      miseConfig
      "$HOME/${homeRelative miseData}"
      "${windowsHome}/AppData/Local/Zed/db/0-stable"
    ]
    # Pi's settings name the extensions through a link. Sharing paths inside it makes
    # the sandbox recreate the link, which Node needs to find their dependencies.
    ++ hm.programs.pi-coding-agent.settings.packages;
    roFiles = [
      "$HOME/${configFile."git/config".target}"
      "$HOME/${configFile."varlock/agents/.env.schema".target}"
      "$HOME/${piSchema}"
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
    allowedHostPorts = lib.optional pirc.enable pirc.relayPort;
    allowUnixSockets = true;
    allowNix = true;
    allowHeadlessBrowsers = [ "chromium" ];

    env =
      home.sessionVariables
      // lib.genAttrs [
        "COLORTERM"
        "LANG"
        "TERM_PROGRAM"
        "TMUX_PANE"
        "WSL_DISTRO_NAME"
        "ZED_TERM"
      ] (name: "\${${name}:-}")
      // {
        CLAUDE_CONFIG_DIR = inState "claude";
        PI_LENS_HOME = inState "pi-lens";
        # Pi must not write to the caches that programs outside the sandbox read.
        XDG_CACHE_HOME = cacheDir;
        NUGET_PACKAGES = "${cacheDir}/nuget";
        npm_config_cache = "${cacheDir}/npm";
        # The sandbox cannot follow the link in ~/.config/mise out of the Nix store.
        MISE_GLOBAL_CONFIG_FILE = "${miseConfig}/config.toml";
        NIX_LD = dynamicLinker;
        NIX_LD_LIBRARY_PATH = lib.makeLibraryPath config.programs.nix-ld.libraries;
        # There is no DNS inside, so Node scripts need the proxy too.
        NODE_USE_ENV_PROXY = "1";
        # Without fonts, a headless browser draws no text.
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
        # library's own, so entry 0 has to stay.
        GIT_CONFIG_COUNT = "3";
        GIT_CONFIG_KEY_0 = "user.useConfigOnly";
        GIT_CONFIG_VALUE_0 = "true";
        GIT_CONFIG_KEY_1 = "url.https://github.com/.insteadOf";
        GIT_CONFIG_VALUE_1 = "git@github.com:";
        GIT_CONFIG_KEY_2 = "url.https://github.com/.insteadOf";
        GIT_CONFIG_VALUE_2 = "ssh://git@github.com/";
      }
      // lib.optionalAttrs pirc.enable {
        inherit (config.environment.sessionVariables) PIRC_RELAY PIRC_PIRCD;
      };

    injectedCredentials = lib.mapAttrs token {
      CLAUDE_CODE_OAUTH_TOKEN = {
        prefix = "sk-ant-oat01-";
        hosts."api.anthropic.com".scheme = "bearer";
      };
      CONTEXT7_API_KEY = {
        prefix = "ctx7sk-";
        hosts."mcp.context7.com".scheme = "bearer";
      };
      GH_TOKEN = {
        prefix = "github_pat_";
        hosts."api.github.com".scheme = "bearer";
        hosts."github.com" = {
          scheme = "basic";
          username = "x-access-token";
        };
      };
    };
  };
in
{
  environment.systemPackages = [ pi ];

  # The sandbox gives Pi this user's Nix access, and a trusted user is as good as root.
  nix.settings.trusted-users = lib.mkForce [ "root" ];

  home-manager.users.${user} =
    { lib, ... }:
    {
      programs.pi-coding-agent = {
        package = lib.mkForce null;
        appendSystem = ''
          You run in a sandbox with these limits:

          - Keep your changes in the project folder and `~/.pi`. Most other paths are hidden, read-only or temporary.
          - Create Git worktrees inside the project, in `.worktrees/`.
          - `.git/config` is read-only. `git push -u` prints an error about it, but the push works. No upstream is recorded.
          - SSH and sudo do not work. Git uses HTTPS for GitHub.
          - `.env` files in the project folder look empty.
        '';
      };

      home.file = {
        # The sandbox has no DNS, so the proxy resolves host names.
        ".pi/agent/web-search.json".text = builtins.toJSON {
          ssrf.trustEnvProxy = true;
          fetchRouting.allowRemoteHostedProviders = false;
        };
        # The sandbox does not start while a folder that it can write is missing.
        "${pircDir}/.keep".text = "";
        "${stateDir}/.keep".text = "";
      };

      # Copies, not links into ~/.dotfiles. The sandbox cannot follow those, and
      # varlock runs the schemas outside it, where Pi must not be able to edit them.
      xdg.configFile."varlock/agents/.env.schema".source =
        lib.mkForce ../../home/.config/varlock/agents/.env.schema;
      xdg.configFile."varlock/pi/.env.schema".source = ../../home/.config/varlock/pi/.env.schema;
    };
}
