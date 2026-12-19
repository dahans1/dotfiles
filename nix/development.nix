{ pkgs, ... }:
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
      pkgs.dotnet-sdk_11
      pkgs.python3
    ];
    sessionVariables.DOTNET_ROOT = "${pkgs.dotnet-sdk_11}/share/dotnet";
  };
}
