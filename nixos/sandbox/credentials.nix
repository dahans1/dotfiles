# The tokens that agents.nix hands out, each with its stand-in and the hosts it is for.
{
  lib,
  pkgs,
  paths,
}:
let
  inherit (paths) homeRelative miseShims schema;
in
# No stand-in is written out in full, or `varlock scan` would find it in this repo.
lib.mapAttrs
  (name: { prefix, hosts }: {
    inherit hosts;
    placeholder = "${prefix}stand-in";
    # Runs in the home folder, so a project's mise config cannot pick the program
    # that reads the tokens. The library cannot take double quotes here.
    secret = "$(cd ~ && PATH=${pkgs.nodejs_26}/bin:$PATH ${homeRelative miseShims}/varlock printenv ${name} --path ${dirOf schema}/)";
  })
  {
    CLAUDE_CODE_OAUTH_TOKEN = {
      prefix = "sk-ant-oat01-";
      hosts."api.anthropic.com".scheme = "bearer";
    };
    CONTEXT7_API_KEY = {
      prefix = "ctx7sk-";
      hosts."mcp.context7.com".scheme = "bearer";
    };
    GH_TOKEN = {
      prefix = "github_pat_";
      hosts."api.github.com".scheme = "bearer";
      hosts."github.com" = {
        scheme = "basic";
        username = "x-access-token";
      };
    };
  }
