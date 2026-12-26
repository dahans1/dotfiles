{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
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
      # pstack has no model table for claude-bridge and would fall back to anthropic.
      ".pi/agent/pstack-models.md".text = ''
        pi models: opus=claude-bridge/claude-opus-5-6, fable=claude-bridge/claude-fable-5-2, sonnet=claude-bridge/claude-sonnet-5-6, haiku=claude-bridge/claude-haiku-5-5
      '';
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
        # Pi installs these from npm and GitHub.
        packages = [
          "npm:pi-lens@4.6.2"
          "npm:@christophesamueldhp/pistatusline@0.1.5"
          "npm:pi-claude-bridge@0.13.4"
          "npm:@ldelossa/pi-ide@0.7.0"
          "npm:@saifymatteo/pi-x-ide@1.25.3"
          "npm:pi-web-access@0.49.0"
          "npm:@nicknisi/pi-codesearch@0.3.17"
          "git:github.com/michael-denyer/pstack-claude@8c884415949b760d67671f030ee275be78cf7dbd" # v1.0.2
        ];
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
