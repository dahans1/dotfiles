{
  agents,
  extensions,
  state,
}:
{ config, lib, ... }:
{
  # The /home mask drops a link unless its folder is shared, so the link to Pi's
  # extensions goes into a folder that Pi can read.
  xdg.dataFile."pi-extensions".target = "${extensions}/node_modules";

  programs = {
    claude-code.package = lib.mkForce null;
    opencode.package = lib.mkForce null;
    pi-coding-agent = {
      package = lib.mkForce null;
      appendSystem = ''
        You run in a sandbox with these limits:

        - You can change the folder you started in, its Git data and `~/.pi`. Most other paths are hidden or read-only.
        - Create Git worktrees inside the project, in `.worktrees/`.
        - SSH, sudo and local servers do not work. Git uses HTTPS for GitHub.
        - nono hides existing `.env` and `.env.local` files in the folder you started in.
      '';
    };
  };

  home.file = {
    ".pi/agent/web-search.json".text = builtins.toJSON {
      ssrf.trustEnvProxy = true;
      fetchRouting.allowRemoteHostedProviders = false;
    };
  }
  # nono can only share a folder that exists.
  // lib.genAttrs' (
    [ "${config.home.homeDirectory}/.agents" ]
    ++ map state (lib.attrNames agents)
    ++ lib.concatLists (lib.catAttrs "rwDirs" (lib.attrValues agents))
  ) (dir: lib.nameValuePair "${dir}/.keep" { text = ""; });

  xdg.configFile = {
    # A copy, not a link into ~/.dotfiles. varlock reads the schema outside the
    # sandbox, so an agent must not be able to edit it.
    "varlock/agents/.env.schema" = lib.mkForce {
      text = builtins.readFile ../../home/.config/varlock/agents/.env.schema + ''

        # From `claude setup-token`.
        # @optional @sensitive
        CLAUDE_CODE_OAUTH_TOKEN=

        # A fine-grained GitHub token.
        # @optional @sensitive
        GH_TOKEN=

        # Git over HTTPS sends the token as a password.
        # @optional @sensitive
        GH_GIT_BASIC_AUTH=if($GH_TOKEN, concat("x-access-token:", $GH_TOKEN))
      '';
    };
    # Sandboxes share OpenCode's state folder but not a network, so one session's
    # background service would replace another's registration.
    "opencode/service.json".text = builtins.toJSON { disabled = true; };
  };
}
