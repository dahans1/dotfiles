{
  config,
  dotfiles,
  lib,
  linkConfig,
  pkgs,
  pkgsUnstable,
  ...
}:
{
  home = {
    # Keep mise tools on PATH for processes that don't run `mise activate`.
    sessionPath = [ "${config.xdg.dataHome}/mise/shims" ];
    # A failed download warns instead of failing the switch, which on WSL also
    # runs at boot.
    activation.lockAndInstallMiseTools = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      mise=${lib.getExe config.programs.mise.package}
      { run $mise -C "$HOME" lock --global && run $mise -C "$HOME" install; } ||
        warnEcho "mise tools not installed; rebuild again when online"
    '';
  };

  xdg.configFile = linkConfig [
    "mise/config.toml"
    # Outside the store, so `mise lock` can update it.
    "mise/mise.lock"
    "varlock/agents/.env.schema"
    "wezterm/wezterm.lua"
  ];

  assertions = [
    {
      assertion = lib.versionOlder pkgs.mise.version "2026.11.10";
      message = "Stable now has mise ${pkgs.mise.version}. Replace every use of mise from unstable, and remove this assertion.";
    }
  ];

  programs = {
    mise = {
      enable = true;
      # Before 2026.11.10, mise drops keys it does not know from a locked mise.lock.
      package = pkgsUnstable.mise;
    };

    zsh = {
      enable = true;
      # ghost text from history
      autosuggestion.enable = true;
      # commands turn green when valid
      syntaxHighlighting.enable = true;
      # Only where this profile installs the agents. The sandbox on WSL reads the secrets itself.
      initContent = lib.mkIf (config.programs.opencode.package != null) ''
        source "${dotfiles}/home/.config/varlock/agents/shell.sh"
      '';
      shellAliases = {
        ".." = "cd ..";

        # for when bun.lock is the only merge conflict
        bunfix = "rm bun.lock && bun install && git add bun.lock && git rebase --continue";
      };
    };
  };
}
