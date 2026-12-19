{ lib, pkgs, ... }:
{
  imports = [ ./devices.nix ];

  assertions = [
    (lib.hm.assertions.assertPlatform "macos/home.nix" pkgs lib.platforms.darwin)
  ];

  # The Homebrew cask provides Ghostty.
  programs.ghostty.enable = true;
}
