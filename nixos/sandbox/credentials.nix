{
  hm,
  lib,
  pkgs,
}:
names:
let
  inherit (hm) home xdg;
  github = {
    env_var = "GH_TOKEN";
    phantom_format = "ghp_{}";
  };
  routes = lib.getAttrs names {
    claude_token = {
      upstream = "https://api.anthropic.com";
      env_var = "CLAUDE_CODE_OAUTH_TOKEN";
      phantom_format = "sk-ant-oat01-{}";
    };
    context7_token = {
      upstream = "https://mcp.context7.com";
      env_var = "CONTEXT7_API_KEY";
    };
    github_api = github // {
      upstream = "https://api.github.com";
    };
    github_git = github // {
      upstream = "https://github.com";
      inject_mode = "basic_auth";
      item = "GH_GIT_BASIC_AUTH";
    };
  };
in
{
  custom_credentials = lib.mapAttrs (
    name: route: removeAttrs route [ "item" ] // { credential_key = "cmd://${name}"; }
  ) routes;
  credential_capture = lib.mapAttrs (_: route: {
    # Do not use the mise shim. The global mise config links into a checkout that
    # an agent can edit.
    command = [
      # nono resolves the env symlink, so coreutils needs the applet's name.
      "${pkgs.coreutils}/bin/coreutils"
      "--coreutils-prog=env"
      "-C"
      home.homeDirectory
      "PATH=${pkgs.nodejs_26}/bin:/run/current-system/sw/bin"
      "${pkgs.nodejs_26}/bin/node"
      "${xdg.dataHome}/mise/installs/npm-varlock/global/node_modules/varlock/bin/cli.js"
      "printenv"
      (route.item or route.env_var)
      "--path"
      "${xdg.configHome}/varlock/agents/"
    ];
    timeout_secs = 30;
  }) routes;
}
