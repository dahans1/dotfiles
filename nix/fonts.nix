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
  inherit (font) family;
  # A pkgs.nerd-fonts attribute name. Absent for a font installed by hand.
  package = lib.mapNullable (name: pkgs.nerd-fonts.${name}) (font.package or null);
in
{
  fonts.fontconfig.enable = true;
  fonts.fontconfig.defaultFonts.monospace = [ family ];
  home.packages = lib.optional (package != null) package;
  programs.zed-editor.userSettings.buffer_font_family = family;
  xdg.configFile."font.json".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/font.json";

  # Chocolatey uses the upstream archive name.
  windows.packages = lib.optional (
    package != null
  ) "nerd-fonts-${lib.removeSuffix ".tar.xz" package.src.name}";
}
