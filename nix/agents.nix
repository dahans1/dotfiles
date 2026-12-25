{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  nodejs = pkgs.nodejs_26;
  cli = pkgs.callPackage ./cli { inherit nodejs; };
in
{
  # The npm lock pins the agent helpers and Vite+ to one Node runtime.
  home = {
    packages = [
      # keep-sorted start
      cli
      nodejs
      pkgsUnstable.opencode
      # keep-sorted end
    ];
    file = {
      ".pi/agent/pistatusline/settings.json".source = ../home/.pi/agent/pistatusline/settings.json;
      ".pi/agent/claude-bridge.json".text = builtins.toJSON {
        provider.pathToClaudeCodeExecutable = lib.getExe config.programs.claude-code.finalPackage;
      };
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
        # Pi installs these from npm.
        packages = [
          "npm:pi-lens@4.6.2"
          "npm:@christophesamueldhp/pistatusline@0.1.5"
          "npm:pi-claude-bridge@0.13.4"
          "npm:@ldelossa/pi-ide@0.7.0"
          "npm:@saifymatteo/pi-x-ide@1.25.3"
          "npm:pi-web-access@0.49.0"
          "npm:@nicknisi/pi-codesearch@0.3.17"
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
