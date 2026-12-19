{ lib, pkgs, ... }:
let
  font = "iMWritingMono Nerd Font Mono";
in
{
  imports = [
    ../nix/home.nix
    ../linux/home.nix
  ];

  assertions = [
    (lib.hm.assertions.assertPlatform "nixos/home.nix" pkgs lib.platforms.linux)
  ];

  fonts.fontconfig.defaultFonts.monospace = [ font ];
  programs.ghostty.settings.font-family = font;
}
