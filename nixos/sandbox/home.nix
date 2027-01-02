# The Home Manager side of the sandbox.
{ agents, state }:
{ config, lib, ... }:
{
  programs = {
    claude-code.package = lib.mkForce null;
    codex.package = lib.mkForce null;
    opencode.package = lib.mkForce null;
    pi-coding-agent = {
      package = lib.mkForce null;
      appendSystem = ''
        You run in a sandbox with these limits:

        - Keep your changes in the project folder and `~/.pi`. Most other paths are hidden, read-only or temporary.
        - Create Git worktrees inside the project, in `.worktrees/`.
        - `.git/config` is read-only. `git push -u` prints an error about it, but the push works. No upstream is recorded.
        - SSH and sudo do not work. Git uses HTTPS for GitHub.
        - `.env` files in the project folder look empty.
      '';
    };
  };

  home.file = {
    # The sandbox has no DNS, so the proxy resolves host names.
    ".pi/agent/web-search.json".text = builtins.toJSON {
      ssrf.trustEnvProxy = true;
      fetchRouting.allowRemoteHostedProviders = false;
    };
  }
  # A sandbox does not start while a folder that it shares is missing.
  // lib.genAttrs' (
    [ "${config.home.homeDirectory}/.agents" ]
    ++ map state (lib.attrNames agents)
    ++ lib.concatLists (lib.catAttrs "rwDirs" (lib.attrValues agents))
  ) (dir: lib.nameValuePair "${dir}/.keep" { text = ""; });

  xdg.configFile = {
    # A copy, not a link into ~/.dotfiles. The sandbox cannot follow that, and
    # varlock reads the schema outside it, where an agent must not edit it.
    "varlock/agents/.env.schema" = lib.mkForce {
      text = builtins.readFile ../../home/.config/varlock/agents/.env.schema + ''

        # From `claude setup-token`.
        # @optional @sensitive
        CLAUDE_CODE_OAUTH_TOKEN=

        # A fine-grained GitHub token.
        # @optional @sensitive
        GH_TOKEN=
      '';
    };
    # Sandboxes share OpenCode's state folder but not a network, so one session's
    # background service would replace another's registration.
    "opencode/service.json".text = builtins.toJSON { disabled = true; };
  };
}
