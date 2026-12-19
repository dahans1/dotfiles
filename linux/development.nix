{ lib, pkgs, ... }:
{
  assertions = [
    (lib.hm.assertions.assertPlatform "linux/development.nix" pkgs lib.platforms.linux)
  ];

  home = {
    packages = with pkgs; [
      conda
      google-chrome
      playwright-test
      xvfb-run
    ];
    sessionVariables.PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
  };
}
