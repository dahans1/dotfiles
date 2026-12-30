{
  lib,
  pkgs,
  ...
}:
{
  imports = [ ./devices.nix ];

  assertions = [
    (lib.hm.assertions.assertPlatform "hosts/mac/home.nix" pkgs lib.platforms.darwin)
  ];
}
