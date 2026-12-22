{ lib, pkgs, ... }:
{
  imports = [
    ../nix/home.nix
    ../linux/home.nix
    ../nix/development.nix
    ../linux/development.nix
    ../nix/agents.nix
    ../nix/editors.nix
  ];

  assertions = [
    (lib.hm.assertions.assertPlatform "nixos/home.nix" pkgs lib.platforms.linux)
  ];
}
