{ pkgs, ... }:
{
  home = {
    packages = with pkgs; [
      # keep-sorted start
      cloudflared
      cmake
      conda
      dotnet-sdk_11
      gnumake
      google-chrome
      playwright-test
      python3
      stdenv.cc
      tmux
      xvfb-run
      # keep-sorted end
    ];
    sessionVariables = {
      DOTNET_ROOT = "${pkgs.dotnet-sdk_11}/share/dotnet";
      PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
    };
  };
}
