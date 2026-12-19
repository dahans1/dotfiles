{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # Language servers used by the remote editor.
    bash-language-server
    package-version-server
    vscode-langservers-extracted
    tailwindcss-language-server
    vtsls
    yaml-language-server
  ];

  programs.zed-editor = {
    enable = true;
    package = null;
    extensions = [
      "csharp"
      "dockerfile"
      "emmet"
      "html"
      "nix"
      "svelte"
      "toml"
    ];
  };

  # Keep stock Neovim defaults and give it a managed entry point.
  xdg.configFile."nvim/init.lua".text = ''
    -- Add personal Neovim settings here.
  '';
}
