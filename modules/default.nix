{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    ./git
  ];

  # Every host gets `base`.
  flake.modules.homeManager = lib.genAttrs [ "linux" "mac" "wsl" ] (_: {
    imports = [ config.flake.modules.homeManager.base ];
  });
}
