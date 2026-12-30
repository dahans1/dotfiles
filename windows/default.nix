{
  config,
  inputs,
  lib,
  ...
}:
let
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
in
{
  options.windows.packages = lib.mkOption {
    type = with lib.types; attrsOf (attrsOf (nullOr str));
    description = "App versions by WinGet source and ID. Renovate updates them. Apps that update themselves can be newer.";
  };

  config.perSystem =
    { pkgs, system, ... }:
    let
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
          }) config.windows.packages;
        }
      );
    in
    lib.mkIf (system == "x86_64-linux") {
      packages.windows = pkgs.writeShellApplication {
        name = "windows-switch";
        runtimeInputs = [ pkgs.chezmoi ];
        text = ''
          profile=$(powershell.exe -NoProfile -Command '[Environment]::GetFolderPath("UserProfile")' | tr -d '\r')
          profile=$(wslpath "''${profile:?}")

          # Overwrite manual edits instead of asking.
          chezmoi apply --force --source ${inputs.self}/windows/chezmoi --destination "$profile"
          winget.exe import --import-file "$(wslpath -w ${manifest})"
        '';
      };
    };
}
