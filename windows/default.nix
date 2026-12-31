{
  lib,
  pkgs,
  self,
}:
let
  # Renovate updates these versions. Apps that update themselves can be newer.
  shared = lib.attrVals (import ../nix/apps.nix) {
    # keep-sorted start
    discord.winget."Discord.Discord" = "1.0.9275";
    docker-desktop.winget."Docker.DockerDesktop" = "4.103.0";
    hermes-desktop.msstore."9PMXK8CZC7KR" = null; # The Store picks the version.
    linear.winget."LinearOrbit.Linear" = "1.32.10";
    obsidian.winget."Obsidian.Obsidian" = "1.16.2";
    # keep-sorted end
  };
  windowsOnly.winget = {
    # keep-sorted start
    "DEVCOM.JetBrainsMonoNerdFont" = "3.3.0";
    "Tailscale.Tailscale" = "1.106.6";
    "wez.wezterm" = "20240203-110809-5046fc22";
    "ZedIndustries.Zed" = "1.33.0";
    # keep-sorted end
  };
  packages = lib.foldl' lib.recursiveUpdate windowsOnly shared;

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
  # Only an import file can give each package its own version.
  manifest = pkgs.writeText "winget.json" (
    builtins.toJSON {
      "$schema" = "https://aka.ms/winget-packages.schema.2.0.json";
      Sources = lib.mapAttrsToList (Name: versions: {
        SourceDetails = sources.${Name} // {
          inherit Name;
        };
        Packages = lib.mapAttrsToList (
          PackageIdentifier: Version:
          { inherit PackageIdentifier; } // lib.optionalAttrs (Version != null) { inherit Version; }
        ) versions;
      }) packages;
    }
  );
in
pkgs.writeShellApplication {
  name = "windows-switch";
  runtimeInputs = [ pkgs.chezmoi ];
  text = ''
    profile=$(powershell.exe -NoProfile -Command '[Environment]::GetFolderPath("UserProfile")' | tr -d '\r')
    profile=$(wslpath "''${profile:?}")

    # Overwrite manual edits instead of asking.
    chezmoi apply --force --source ${self}/windows/chezmoi --destination "$profile"
    winget.exe import --import-file "$(wslpath -w ${manifest})"
  '';
}
