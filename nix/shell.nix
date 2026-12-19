{ config, dotfiles, ... }:
{
  home.file.".config/varlock/agents/.env.schema".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/varlock/agents/.env.schema";

  # Keep the Lua source accessible to the Windows client as well.
  xdg.configFile."wezterm/wezterm.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/wezterm/wezterm.lua";

  programs = {
    mise = {
      enable = true;
      # Respect Node versions pinned in .nvmrc and .node-version.
      globalConfig.settings.idiomatic_version_file_enable_tools = [ "node" ];
    };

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

    ghostty = {
      # Hosts opt in to config management and supply the terminal.
      package = null;
      settings.bell-features = "no-system,no-audio,no-attention,no-title,no-border";
    };
  };
}
