{ isWSL, lib, ... }:

let
  shared = builtins.attrValues (import ../nix/apps.nix);
  font = lib.importJSON ../home/.config/font.json;
  winget =
    builtins.catAttrs "winget" shared
    ++ [
      # keep-sorted start
      "wez.wezterm"
      "ZedIndustries.Zed"
      # keep-sorted end
    ]
    ++ lib.optional (font ? package && font ? winget) font.winget;
  msstore = builtins.catAttrs "msstore" shared;
  packages = ids: map (PackageIdentifier: { inherit PackageIdentifier; }) ids;
in
{
  xdg.configFile."windows/winget.json" = lib.mkIf isWSL {
    text = builtins.toJSON {
      "$schema" = "https://aka.ms/winget-packages.schema.2.0.json";
      Sources = [
        {
          Packages = packages winget;
          SourceDetails = {
            Name = "winget";
            Argument = "https://cdn.winget.microsoft.com/cache";
            Identifier = "Microsoft.Winget.Source_8wekyb3d8bbwe";
            Type = "Microsoft.PreIndexed.Package";
          };
        }
      ]
      ++ lib.optional (msstore != [ ]) {
        Packages = packages msstore;
        SourceDetails = {
          Name = "msstore";
          Argument = "https://storeedgefd.dsx.mp.microsoft.com/v9.0";
          Identifier = "StoreEdgeFD";
          Type = "Microsoft.Rest";
        };
      };
    };
  };
}
