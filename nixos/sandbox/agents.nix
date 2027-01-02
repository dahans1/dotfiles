# What each agent may reach, on top of what mk-agent.nix gives all of them.
{
  config,
  hm,
  lib,
  pkgs,
  pkgsUnstable,
  state,
  windowsHome,
}:
let
  inherit (hm) home xdg;
  inherit (config.services) pirc;
  credentials = import ./credentials.nix { inherit lib pkgs xdg; };
  skills = "${home.homeDirectory}/.agents";
in
{
  pi = {
    pkg = pkgsUnstable.pi-coding-agent;
    injectedCredentials = { inherit (credentials) CLAUDE_CODE_OAUTH_TOKEN CONTEXT7_API_KEY GH_TOKEN; };
    rwDirs = [
      "${home.homeDirectory}/.pi"
      "${xdg.configHome}/pirc"
    ];
    roDirs = [
      skills
      "${windowsHome}/AppData/Local/Zed/db/0-stable"
    ]
    # Pi's settings name the extensions through a link. Sharing paths inside it makes
    # the sandbox recreate the link, which Node needs to find their dependencies.
    ++ hm.lib.pi.extensionDirs;
    allowedHostPorts = lib.optional pirc.enable pirc.relayPort;
    env = {
      CLAUDE_CONFIG_DIR = "${state "pi"}/claude";
      PI_LENS_HOME = "${state "pi"}/pi-lens";
    };
  };
  claude = {
    pkg = pkgsUnstable.claude-code;
    injectedCredentials = { inherit (credentials) CLAUDE_CODE_OAUTH_TOKEN GH_TOKEN; };
    env.CLAUDE_CONFIG_DIR = "${state "claude"}/claude";
  };
  codex = {
    pkg = pkgsUnstable.codex;
    injectedCredentials = { inherit (credentials) CONTEXT7_API_KEY GH_TOKEN; };
    rwDirs = [ "${home.homeDirectory}/.codex" ];
    roDirs = [ skills ];
  };
  opencode = {
    pkg = pkgsUnstable.opencode;
    injectedCredentials = { inherit (credentials) CONTEXT7_API_KEY GH_TOKEN; };
    rwDirs = map (base: "${base}/opencode") [
      xdg.configHome
      xdg.dataHome
      xdg.stateHome
    ];
    roDirs = [ skills ];
  };
}
