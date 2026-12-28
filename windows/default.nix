{
  lib,
  pkgs,
  self,
}:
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

  packages = {
    msstore = builtins.catAttrs "msstore" shared;
    winget =
      builtins.catAttrs "winget" shared
      ++ fonts.${font.package}
      ++ [
        # keep-sorted start
        "Docker.DockerDesktop"
        "LinearOrbit.Linear"
        "wez.wezterm"
        "ZedIndustries.Zed"
        # keep-sorted end
      ];
  };
  # WinGet matches these against `winget source export`.
  sources = {
    msstore = {
      Argument = "https://storeedgefd.dsx.mp.microsoft.com/v9.0";
      Identifier = "StoreEdgeFD";
      Type = "Microsoft.Rest";
    };
    winget = {
      Argument = "https://cdn.winget.microsoft.com/cache";
      Identifier = "Microsoft.Winget.Source_8wekyb3d8bbwe";
      Type = "Microsoft.PreIndexed.Package";
    };
  };
  manifest = pkgs.writeText "winget.json" (
    builtins.toJSON {
      "$schema" = "https://aka.ms/winget-packages.schema.2.0.json";
      Sources = lib.mapAttrsToList (Name: ids: {
        Packages = map (PackageIdentifier: { inherit PackageIdentifier; }) ids;
        SourceDetails = sources.${Name} // {
          inherit Name;
        };
      }) packages;
    }
  );
in
pkgs.writeShellApplication {
  name = "windows-switch";
  runtimeInputs = [ pkgs.chezmoi ];
  text = ''
    # cmd.exe warns on stderr when WSL starts it outside a Windows drive.
    profile=$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')
    profile=$(wslpath "''${profile:?}")

    # The repo owns these files. Replace manual edits instead of asking.
    chezmoi apply --force --source ${self}/windows/chezmoi --destination "$profile"
    winget.exe import --import-file "$(wslpath -w ${manifest})" --no-upgrade
  '';
}
