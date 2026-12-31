{
  flake.modules = {
    homeManager = {
      base =
        { config, linkConfig, ... }:
        let
          monospace = builtins.head config.fonts.fontconfig.defaultFonts.monospace;
        in
        {
          xdg.configFile = linkConfig [ "wezterm/wezterm.lua" ] // {
            # wezterm.lua loads this module.
            "wezterm/font.lua".text = ''
              return "${monospace}"
            '';
          };
        };

      mac =
        { config, linkConfig, ... }:
        {
          xdg.configFile = linkConfig [ "ghostty/config" ] // {
            # The linked config includes this file.
            "ghostty/font".text =
              "font-family = ${builtins.head config.fonts.fontconfig.defaultFonts.monospace}\n";
          };
        };
    };

    darwin.mac = _: { homebrew.casks = [ "ghostty" ]; };
  };

  windows.packages.winget."wez.wezterm" = "20240203-110809-5046fc22";
}
