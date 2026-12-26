{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  pstack = "${config.xdg.dataHome}/mise/installs/npm-open-pstack/global/node_modules/open-pstack/plugin";
in
{
  home = {
    # Node runs the npm tools from mise and installs Pi's extensions.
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
          # Send only Pi's system prompt, without Claude Code's in front.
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
        packages = [
          # keep-sorted start
          "npm:@christophesamueldhp/pistatusline@0.1.5"
          "npm:@ldelossa/pi-ide@0.7.0"
          "npm:@nicknisi/pi-codesearch@0.3.17"
          "npm:@saifymatteo/pi-x-ide@1.25.3"
          "npm:pi-claude-bridge@0.13.4"
          "npm:pi-lens@4.6.2"
          "npm:pi-web-access@0.49.0"
          # keep-sorted end
        ];
        # mise installs pstack. Its npm package doesn't tell Pi what to load.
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
