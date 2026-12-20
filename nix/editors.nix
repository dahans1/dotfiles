{ pkgs, ... }:
{
  # Language servers used by the remote editor.
  home.packages = with pkgs; [
    # keep-sorted start
    bash-language-server
    package-version-server
    tailwindcss-language-server
    vscode-langservers-extracted
    vtsls
    yaml-language-server
    # keep-sorted end
  ];

  programs.zed-editor = {
    enable = true;
    package = null;
    extensions = [
      # keep-sorted start
      "csharp"
      "dockerfile"
      "emmet"
      "html"
      "nix"
      "svelte"
      "toml"
      # keep-sorted end
    ];
  };

  # Keep stock Neovim defaults and give it a managed entry point.
  xdg.configFile."nvim/init.lua".text = ''
    -- Add personal Neovim settings here.
  '';
}
