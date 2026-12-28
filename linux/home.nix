{
  hermesDesktop,
  isWSL,
  lib,
  pkgs,
  ...
}:
let
  packages = pkgs // {
    hermes-desktop = hermesDesktop;
  };
in
{
  home.packages = lib.mkIf (!isWSL) (lib.attrVals (import ../nix/apps.nix) packages);
}
