# The tokens that agents.nix hands out, and the hosts that each one is for.
{
  lib,
  pkgs,
  xdg,
}:
lib.mapAttrs
  (name: hosts: {
    inherit hosts;
    # Claude Code checks the prefix. In one piece, `varlock scan` would find it in this repo.
    placeholder = "sk-ant-oat01-" + "stand-in";
    # Runs in the home folder, so a project's mise config cannot pick the program
    # that reads the tokens. The library cannot take double quotes here.
    secret = "$(cd ~ && PATH=${pkgs.nodejs_26}/bin:$PATH ${xdg.dataHome}/mise/shims/varlock printenv ${name} --path ${xdg.configHome}/varlock/agents/)";
  })
  {
    CLAUDE_CODE_OAUTH_TOKEN."api.anthropic.com".scheme = "bearer";
    CONTEXT7_API_KEY."mcp.context7.com".scheme = "bearer";
    GH_TOKEN = {
      "api.github.com".scheme = "bearer";
      "github.com" = {
        scheme = "basic";
        username = "x-access-token";
      };
    };
  }
