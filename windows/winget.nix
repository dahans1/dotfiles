{ isWSL, lib, ... }:

let
  # Nous Research publishes Hermes in the Microsoft Store, not the winget source.
  shared = lib.attrVals (import ../nix/apps.nix) {
    # keep-sorted start
    discord.winget = "Discord.Discord";
    hermes-desktop.msstore = "9PMXK8CZC7KR";
    obsidian.winget = "Obsidian.Obsidian";
    # keep-sorted end
  };
  font = lib.importJSON ../home/.config/font.json;
  # WinGet has no other Nerd Font. Map one you install by hand to [ ].
  fonts.jetbrains-mono = [ "DEVCOM.JetBrainsMonoNerdFont" ];
  winget =
    builtins.catAttrs "winget" shared
    ++ [
      # keep-sorted start
      "Docker.DockerDesktop"
      "LinearOrbit.Linear"
      "wez.wezterm"
      "ZedIndustries.Zed"
      # keep-sorted end
    ]
    ++ lib.optionals (font ? package) fonts.${font.package};
  msstore = builtins.catAttrs "msstore" shared;
  source =
    Name: ids: details:
    lib.optional (ids != [ ]) {
      Packages = map (PackageIdentifier: { inherit PackageIdentifier; }) ids;
      SourceDetails = details // {
        inherit Name;
      };
    };
in
{
  xdg.configFile."windows/winget.json" = lib.mkIf isWSL {
    text = builtins.toJSON {
      "$schema" = "https://aka.ms/winget-packages.schema.2.0.json";
      Sources =
        source "winget" winget {
          Argument = "https://cdn.winget.microsoft.com/cache";
          Identifier = "Microsoft.Winget.Source_8wekyb3d8bbwe";
          Type = "Microsoft.PreIndexed.Package";
        }
        ++ source "msstore" msstore {
          Argument = "https://storeedgefd.dsx.mp.microsoft.com/v9.0";
          Identifier = "StoreEdgeFD";
          Type = "Microsoft.Rest";
        };
    };
  };
}
