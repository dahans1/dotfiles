{
  config,
  dotfiles,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./devices.nix ];

  assertions = [
    (lib.hm.assertions.assertPlatform "macos/home.nix" pkgs lib.platforms.darwin)
  ];

  xdg.configFile = {
    "ghostty/config".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/ghostty/config";
    # The linked config includes this file.
    "ghostty/font".text =
      "font-family = ${builtins.head config.fonts.fontconfig.defaultFonts.monospace}\n";
  };
}
