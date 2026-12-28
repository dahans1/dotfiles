{ lib, pkgs, ... }:
{
  imports = [
    ../nix/home.nix
    ../nix/development.nix
    ./development.nix
    ../nix/editors.nix
  ];

  assertions = [
    (lib.hm.assertions.assertPlatform "nixos/home.nix" pkgs lib.platforms.linux)
  ];
}
