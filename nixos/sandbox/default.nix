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
  sandbox = agent-sandbox.lib.${pkgs.stdenv.hostPlatform.system};

  homeRelative = lib.removePrefix "${home.homeDirectory}/";
  dotfilesHome = "$HOME/.dotfiles/home";
  # ~/.config/mise can hold tokens too, so agents get only the folder in the checkout.
  miseConfig = "${dotfilesHome}/.config/mise";
  miseData = "${xdg.dataHome}/mise";
  miseShims = "${miseData}/shims";
  schema = configFile."varlock/agents/.env.schema".target;
  pircDir = "${homeRelative xdg.configHome}/pirc";

  stateDir = command: "${homeRelative xdg.stateHome}/${command}-sandbox";
  inState = command: name: "$HOME/${stateDir command}/${name}";

  # No stand-in is written out in full, or `varlock scan` would find it in this repo.
  credentials =
    lib.mapAttrs
      (name: { prefix, hosts }: {
        inherit hosts;
        placeholder = "${prefix}stand-in";
        # Runs in the home folder, so a project's mise config cannot pick the program
        # that reads the tokens. The library cannot take double quotes here.
        secret = "$(cd ~ && PATH=${pkgs.nodejs_26}/bin:$PATH ${homeRelative miseShims}/varlock printenv ${name} --path ${dirOf schema}/)";
      })
      {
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

  # `rwDirs` are relative to the home folder.
  agents = {
    pi = {
      pkg = pkgsUnstable.pi-coding-agent;
      injectedCredentials = { inherit (credentials) CLAUDE_CODE_OAUTH_TOKEN CONTEXT7_API_KEY GH_TOKEN; };
      rwDirs = [
        ".pi"
        pircDir
      ];
      roDirs = [
        "$HOME/.agents"
        "${windowsHome}/AppData/Local/Zed/db/0-stable"
      ]
      # Pi's settings name the extensions through a link. Sharing paths inside it makes
      # the sandbox recreate the link, which Node needs to find their dependencies.
      ++ hm.lib.pi.extensionDirs;
      hostPorts = lib.optional pirc.enable pirc.relayPort;
      env = {
        CLAUDE_CONFIG_DIR = inState "pi" "claude";
        PI_LENS_HOME = inState "pi" "pi-lens";
      }
      // lib.optionalAttrs pirc.enable {
        inherit (config.environment.sessionVariables) PIRC_RELAY PIRC_PIRCD;
      };
    };
    claude = {
      pkg = pkgsUnstable.claude-code;
      injectedCredentials = { inherit (credentials) CLAUDE_CODE_OAUTH_TOKEN GH_TOKEN; };
      env.CLAUDE_CONFIG_DIR = inState "claude" "claude";
    };
    codex = {
      pkg = pkgsUnstable.codex;
      injectedCredentials = { inherit (credentials) CONTEXT7_API_KEY GH_TOKEN; };
      rwDirs = [ ".codex" ];
      roDirs = [ "$HOME/.agents" ];
    };
    opencode = {
      pkg = pkgsUnstable.opencode;
      injectedCredentials = { inherit (credentials) CONTEXT7_API_KEY GH_TOKEN; };
      rwDirs = map (base: "${homeRelative base}/opencode") [
        xdg.configHome
        xdg.dataHome
        xdg.stateHome
      ];
      roDirs = [ "$HOME/.agents" ];
    };
  };

  mkAgent =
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
      cacheDir = inState command "cache";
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
      ++ [ (pkgs.linkFarm "mise-shims" { bin = miseShims; }) ];

      rwDirs = map (dir: "$HOME/${dir}") ([ (stateDir command) ] ++ rwDirs);
      roDirs = [
        miseConfig
        "$HOME/${homeRelative miseData}"
      ]
      ++ roDirs;
      roFiles = [
        "$HOME/${configFile."git/config".target}"
        "$HOME/${schema}"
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

      env =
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
          MISE_GLOBAL_CONFIG_FILE = "${miseConfig}/config.toml";
          NIX_LD = dynamicLinker;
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
        // env;
    };

  unsandboxed = lib.filter (package: agents ? ${package.meta.mainProgram or ""}) home.packages;
in
{
  environment.systemPackages = lib.mapAttrsToList mkAgent agents;

  assertions = [
    {
      assertion = unsandboxed == [ ];
      message = "Remove ${
        lib.concatMapStringsSep ", " lib.getName unsandboxed
      } from Home Manager's home.packages. The per-user profile comes first on PATH, so it would run without the sandbox.";
    }
  ];

  # The sandbox gives an agent this user's Nix access, and a trusted user is as good as root.
  nix.settings.trusted-users = lib.mkForce [ "root" ];

  home-manager.users.${user} =
    { lib, ... }:
    {
      programs = {
        claude-code.package = lib.mkForce null;
        codex.package = lib.mkForce null;
        opencode.package = lib.mkForce null;
        pi-coding-agent = {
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
      };

      home.file = {
        # The sandbox has no DNS, so the proxy resolves host names.
        ".pi/agent/web-search.json".text = builtins.toJSON {
          ssrf.trustEnvProxy = true;
          fetchRouting.allowRemoteHostedProviders = false;
        };
      }
      # A sandbox does not start while a folder that it shares is missing.
      // lib.genAttrs' (
        [ ".agents" ]
        ++ map stateDir (lib.attrNames agents)
        ++ lib.concatLists (lib.catAttrs "rwDirs" (lib.attrValues agents))
      ) (dir: lib.nameValuePair "${dir}/.keep" { text = ""; });

      xdg.configFile = {
        # A copy, not a link into ~/.dotfiles. The sandbox cannot follow that, and
        # varlock reads the schema outside it, where an agent must not edit it.
        "varlock/agents/.env.schema" = lib.mkForce {
          text = builtins.readFile ../../home/.config/varlock/agents/.env.schema + ''

            # From `claude setup-token`.
            # @optional @sensitive
            CLAUDE_CODE_OAUTH_TOKEN=

            # A fine-grained GitHub token.
            # @optional @sensitive
            GH_TOKEN=
          '';
        };
        # Sandboxes share OpenCode's state folder but not a network, so one session's
        # background service would replace another's registration.
        "opencode/service.json".text = builtins.toJSON { disabled = true; };
      };
    };
}
