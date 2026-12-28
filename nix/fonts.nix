{
  config,
  dotfiles,
  lib,
  pkgs,
  ...
}:
let
  # The NL family disables ligatures in every app that uses this font.
  font = lib.importJSON ../home/.config/font.json;
in
{
  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = [ font.family ];
  };
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];
  programs.zed-editor.userSettings.buffer_font_family = font.family;
  xdg.configFile."font.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/font.json";
}
