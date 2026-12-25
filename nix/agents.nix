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
  piModules = ".pi/agent/dotfiles";
  piDir = "${config.home.homeDirectory}/${piModules}";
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
    # Give Pi stable paths even as the locked npm package versions change.
    file = {
      "${piModules}".source = "${cli}/lib/node_modules";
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
        packages = [
          "${piDir}/pi-lens"
          "${piDir}/@christophesamueldhp/pistatusline"
          "${piDir}/pi-claude-bridge"
          "${piDir}/@ldelossa/pi-ide"
          "${piDir}/@saifymatteo/pi-x-ide"
          "${piDir}/pi-web-access"
          "${piDir}/@nicknisi/pi-codesearch"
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
