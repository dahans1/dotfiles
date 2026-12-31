{ pkgs, ... }:
let
  # Microsoft's build. The Nix cache can lack the one Nixpkgs builds from source.
  dotnet = pkgs.dotnetCorePackages.sdk_11_0-bin;
in
{
  home = {
    packages = [
      dotnet
      # keep-sorted start
      pkgs.cloudflared
      pkgs.cmake
      pkgs.gnumake
      pkgs.python3
      pkgs.stdenv.cc
      pkgs.tmux
      # keep-sorted end
    ];
    sessionVariables.DOTNET_ROOT = "${dotnet}/share/dotnet";
  };
  xdg.configFile."tmux/tmux.conf".source = ../home/.config/tmux/tmux.conf;
}
