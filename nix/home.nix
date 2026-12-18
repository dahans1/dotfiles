{
  config,
  pkgs,
  pkgsUnstable,
  dotfiles,
  ...
}:

{
  imports = [
    ./fonts.nix
    ./git.nix
  ];

  home = {
    stateVersion = "26.05";
    sessionVariables.EDITOR = "nvim";

    packages =
      with pkgs;
      [
        neovim

        # editor LSP
        nil
        # RFC 166 formatter (was nixfmt-rfc-style; now the default)
        nixfmt
      ]
      ++ (with pkgsUnstable; [
        # Fast-moving CLIs — from nixpkgs-unstable (stable 26.05 lags).
        bun
        gh
        gh-stack
        google-cloud-sdk
        tenv
      ]);

    file = {
      ".config/varlock/agents/.env.schema".source =
        config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/varlock/agents/.env.schema";

      ".config/gh/config.yml".source =
        config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/gh/config.yml";
    };
  };

  # Pinned gh extensions.
  xdg.dataFile."gh/extensions".source = pkgs.linkFarm "gh-extensions" [
    {
      name = pkgsUnstable.gh-stack.pname;
      path = "${pkgsUnstable.gh-stack}/bin";
    }
    {
      # safely clean up merged local branches
      name = pkgs.gh-poi.pname;
      path = "${pkgs.gh-poi}/bin";
    }
    {
      # interactive PR/issue dashboard TUI
      name = pkgs.gh-dash.pname;
      path = "${pkgs.gh-dash}/bin";
    }
  ];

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
        gs = "gh stack";
        gsr = "gh stack rebase --preserve-dates";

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
