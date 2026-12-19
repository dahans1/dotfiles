{ pkgs, ... }:
let
  dotnet = pkgs.dotnet-sdk_11;
  dotnetEf = pkgs.buildDotnetGlobalTool {
    pname = "dotnet-ef";
    version = "11.0.1";
    dotnet-sdk = dotnet;
    nugetHash = "sha256-It6IqRN06mZEgsEfXq7HrXP8kaYYVLsZi2492N67qSA=";
  };
in
{
  home = {
    packages = [
      pkgs.tmux
      pkgs.cloudflared

      # Native builds
      pkgs.stdenv.cc
      pkgs.gnumake
      pkgs.cmake

      # Language runtimes and tooling
      dotnet
      dotnetEf
      pkgs.python3
    ];
    sessionVariables.DOTNET_ROOT = "${dotnet}/share/dotnet";
  };
}
