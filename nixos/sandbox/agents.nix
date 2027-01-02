# What each agent may reach, by command name, on top of what mk-agent.nix gives all of
# them. `rwDirs` are relative to the home folder.
{
  config,
  lib,
  pkgs,
  hm,
  pkgsUnstable,
  windowsHome,
  paths,
}:
let
  inherit (hm) xdg;
  inherit (config.services) pirc;
  inherit (paths) dotAgents homeRelative inState;
  pircDir = "${homeRelative xdg.configHome}/pirc";
  credentials = import ./credentials.nix { inherit lib pkgs paths; };
in
{
  pi = {
    pkg = pkgsUnstable.pi-coding-agent;
    injectedCredentials = { inherit (credentials) CLAUDE_CODE_OAUTH_TOKEN CONTEXT7_API_KEY GH_TOKEN; };
    rwDirs = [
      ".pi"
      pircDir
    ];
    roDirs = [
      "$HOME/${dotAgents}"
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
    roDirs = [ "$HOME/${dotAgents}" ];
  };
  opencode = {
    pkg = pkgsUnstable.opencode;
    injectedCredentials = { inherit (credentials) CONTEXT7_API_KEY GH_TOKEN; };
    rwDirs = map (base: "${homeRelative base}/opencode") [
      xdg.configHome
      xdg.dataHome
      xdg.stateHome
    ];
    roDirs = [ "$HOME/${dotAgents}" ];
  };
}
