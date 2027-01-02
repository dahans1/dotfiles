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
  github = [
    "github_api"
    "github_git"
  ];
in
{
  pi = {
    pkg = pkgsUnstable.pi-coding-agent;
    credentials = [
      "claude_token"
      "context7_token"
    ]
    ++ github;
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
    credentials = [ "claude_token" ] ++ github;
    env.CLAUDE_CONFIG_DIR = "${state "claude"}/claude";
  };
  opencode = {
    pkg = pkgsUnstable.opencode;
    credentials = [ "context7_token" ] ++ github;
    rwDirs = map (base: "${base}/opencode") [
      xdg.configHome
      xdg.dataHome
      xdg.stateHome
    ];
    roDirs = [ skills ];
  };
}
