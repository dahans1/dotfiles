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
        - Headless Chrome opens local pages only. For other websites, use Playwright and pass the server, user name and password from `HTTPS_PROXY` as its `proxy` option.
        - In a project with a `.env.schema`, run commands that need its variables with `varlock run -- <command>`. Secrets are placeholders that only work in HTTPS requests to the site they belong to.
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
    "varlock/agents/.env.schema" = lib.mkForce { source = ./secrets.env.schema; };
    # Sandboxes share OpenCode's state folder but not a network, so one session's
    # background service would replace another's registration.
    "opencode/service.json".text = builtins.toJSON { disabled = true; };
  }
  # Varlock's proxy has no filter option, so each agent imports only its own secrets.
  # The GH_GIT items sign Git in. An agent must not see them, so agents.nix does not list them.
  // lib.mapAttrs' (
    command:
    { secrets, ... }:
    lib.nameValuePair "varlock/agents/${command}/.env.schema" {
      text = ''
        # @import(../, pick=[GH_GIT_USER, GH_GIT_TOKEN, ${lib.concatStringsSep ", " secrets}])
        # ---
      '';
    }
  ) agents;
}
