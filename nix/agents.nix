{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  pstack = "${config.xdg.dataHome}/mise/installs/npm-open-pstack/global/node_modules/open-pstack/plugin";
  piDependencies = (lib.importJSON ./pi/package.json).dependencies;
  piExtensions = pkgs.importNpmLock.buildNodeModules {
    npmRoot = ./pi;
    nodejs = pkgs.nodejs_26;
    # The builder ignores the .npmrc next to package.json.
    derivationArgs.env.npm_config_globalconfig = "${./pi/.npmrc}";
  };
in
{
  # https://github.com/apmantza/pi-lens/issues/6647
  assertions = [
    {
      assertion = lib.versionOlder piDependencies.pi-lens "4.9.1";
      message = "pi-lens ${piDependencies.pi-lens} skips the generated files in .gitattributes. Remove .pi-lens.json and this assertion.";
    }
  ];

  # A fixed path. Pi's settings would keep an entry for every old store path.
  xdg.dataFile."pi-extensions".source = "${piExtensions}/node_modules";
  lib.pi.extensionDirs = map (name: "${config.xdg.dataHome}/pi-extensions/${name}") (
    builtins.attrNames piDependencies
  );

  home = {
    # Node runs the npm tools from mise.
    packages = [
      # keep-sorted start
      pkgs.nodejs_26
      pkgsUnstable.opencode
      # keep-sorted end
    ];
    file = {
      ".pi/agent/pistatusline/settings.json".source = ../home/.pi/agent/pistatusline/settings.json;
      ".pi/agent/claude-bridge.json".text = builtins.toJSON {
        provider = {
          pathToClaudeCodeExecutable = lib.getExe config.programs.claude-code.finalPackage;
          systemPromptPreset = false;
        };
      };
      # pstack adds this whole file to every system prompt, so keep notes about it here.
      # Its `pi models:` line is needed because pstack has no model table for claude-bridge
      # and would fall back to anthropic.
      ".pi/agent/pstack-models.md".source = ../home/.pi/agent/pstack-models.md;
    };
  };

  programs = {
    pi-coding-agent = {
      enable = true;
      package = pkgsUnstable.pi-coding-agent;
      context = ../home/.pi/agent/AGENTS.md;
      mutableSettings = true;
      settings = {
        defaultProvider = "claude-bridge";
        defaultModel = "claude-sonnet-5-6";
        defaultThinkingLevel = "xhigh";
        packages = config.lib.pi.extensionDirs;
        extensions = [ "${pstack}/pi/index.ts" ];
        skills = [ "${pstack}/skills" ];
      };
    };

    # Codex and Rulesync both need to be able to update the local TOML file.
    codex = {
      enable = true;
      package = pkgsUnstable.codex;
      mutableSettings = true;
      settings = {
        model = "gpt-6.2-astra";
        model_reasoning_effort = "xhigh";
      };
    };

    claude-code = {
      enable = true;
      package = pkgsUnstable.claude-code;
    };
  };
}
