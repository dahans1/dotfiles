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
    userSettings.format_on_save = "on";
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

  xdg.configFile."nvim/init.lua".source = ../home/.config/nvim/init.lua;
}
