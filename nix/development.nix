{ pkgs, ... }:
{
  home = {
    packages = [
      # keep-sorted start
      pkgs.cloudflared
      pkgs.cmake
      pkgs.dotnet-sdk_11
      pkgs.gnumake
      pkgs.python3
      pkgs.stdenv.cc
      pkgs.tmux
      # keep-sorted end
    ];
    sessionVariables.DOTNET_ROOT = "${pkgs.dotnet-sdk_11}/share/dotnet";
  };
}
