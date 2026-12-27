{ lib, pkgs, ... }:
{
  assertions = [
    (lib.hm.assertions.assertPlatform "nixos/development.nix" pkgs lib.platforms.linux)
  ];

  home = {
    packages = with pkgs; [
      # keep-sorted start
      conda
      google-chrome
      playwright-test
      xvfb-run
      # keep-sorted end
    ];
    sessionVariables.PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
  };
}
