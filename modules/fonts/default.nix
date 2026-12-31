{
  flake.modules.homeManager.base =
    {
      lib,
      pkgs,
      ...
    }:
    let
      # The NL family disables ligatures in every app that uses this font.
      font = lib.importJSON ../../home/.config/font.json;
    in
    {
      fonts.fontconfig = {
        enable = true;
        defaultFonts.monospace = [ font.family ];
      };
      home.packages = [ pkgs.nerd-fonts.${font.package} ];
    };

  windows.packages.winget."DEVCOM.JetBrainsMonoNerdFont" = "3.3.0";
}
