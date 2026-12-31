{
  config,
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    ./agents
    ./apps
    ./base
    ./editors
    ./fonts
    ./git
    ./shell
    ./terminals
  ];

  # Every host gets `base`.
  flake.modules.homeManager = lib.genAttrs [ "linux" "mac" "wsl" ] (_: {
    imports = [ config.flake.modules.homeManager.base ];
  });
}
