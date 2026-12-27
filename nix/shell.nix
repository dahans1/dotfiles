{
  config,
  dotfiles,
  lib,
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

  xdg.configFile =
    lib.genAttrs
      [
        "mise/config.toml"
        # Outside the store, so `mise lock` can update it.
        "mise/mise.lock"
        "varlock/agents/.env.schema"
        "wezterm/wezterm.lua"
      ]
      (path: {
        source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/${path}";
      });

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
