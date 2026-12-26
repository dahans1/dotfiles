{
  config,
  dotfiles,
  lib,
  ...
}:
{
  home = {
    file.".config/varlock/agents/.env.schema".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/varlock/agents/.env.schema";
    # Keep mise tools on PATH for processes that don't run `mise activate`.
    sessionPath = [ "${config.xdg.dataHome}/mise/shims" ];
    # Lock and install the mise tools on every switch. A failed download warns
    # instead of failing the switch, which on WSL also runs at boot.
    activation.miseInstall = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      mise=${lib.getExe config.programs.mise.package}
      { run $mise -C "$HOME" lock --global && run $mise -C "$HOME" install; } ||
        warnEcho "mise tools not installed; rebuild again when online"
    '';
  };

  xdg.configFile = {
    # Keep the Lua source accessible to the Windows client as well.
    "wezterm/wezterm.lua".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm/wezterm.lua";
    # A real file, so Renovate can bump the tool versions in it.
    "mise/config.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/mise/config.toml";
    # Outside the store, so `mise lock` can update it.
    "mise/mise.lock".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/mise/mise.lock";
  };

  programs = {
    mise.enable = true;

    zsh = {
      enable = true;
      # ghost text from history
      autosuggestion.enable = true;
      # commands turn green when valid
      syntaxHighlighting.enable = true;
      initContent = ''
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
