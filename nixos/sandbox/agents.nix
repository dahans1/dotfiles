{
  config,
  extensions,
  hm,
  lib,
  pkgsUnstable,
  state,
  windowsHome,
}:
let
  inherit (hm) home xdg;
  inherit (config.services) pirc;
  skills = "${home.homeDirectory}/.agents";
in
{
  pi = {
    pkg = pkgsUnstable.pi-coding-agent;
    secrets = [
      "CLAUDE_CODE_OAUTH_TOKEN"
      "CONTEXT7_API_KEY"
      "GH_TOKEN"
    ];
    connectPorts = lib.optional pirc.enable pirc.relayPort;
    rwDirs = [
      "${home.homeDirectory}/.pi"
      "${xdg.configHome}/pirc"
    ];
    roDirs = [
      skills
      "${xdg.dataHome}/${extensions}"
      "${windowsHome}/AppData/Local/Zed/db/0-stable"
    ];
    env = {
      CLAUDE_CONFIG_DIR = "${state "pi"}/claude";
      PI_LENS_HOME = "${state "pi"}/pi-lens";
    };
  };
  claude = {
    pkg = pkgsUnstable.claude-code;
    secrets = [
      "CLAUDE_CODE_OAUTH_TOKEN"
      "GH_TOKEN"
    ];
    env.CLAUDE_CONFIG_DIR = "${state "claude"}/claude";
  };
  opencode = {
    pkg = pkgsUnstable.opencode;
    secrets = [
      "CONTEXT7_API_KEY"
      "GH_TOKEN"
    ];
    rwDirs = map (base: "${base}/opencode") [
      xdg.configHome
      xdg.dataHome
      xdg.stateHome
    ];
    roDirs = [ skills ];
  };
}
