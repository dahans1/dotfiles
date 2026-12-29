{
  config,
  lib,
  linkConfig,
  pkgs,
  ...
}:
{
  imports = [ ./devices.nix ];

  assertions = [
    (lib.hm.assertions.assertPlatform "macos/home.nix" pkgs lib.platforms.darwin)
  ];

  xdg.configFile = linkConfig [ "ghostty/config" ] // {
    # The linked config includes this file.
    "ghostty/font".text =
      "font-family = ${builtins.head config.fonts.fontconfig.defaultFonts.monospace}\n";
  };
}
