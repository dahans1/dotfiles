{
  config,
  lib,
  pkgs,
  ...
}:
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

  # Native Windows apps use the Windows user profile, outside Home Manager.
  home.activation.windowsFont = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run env NODE_PATH=${config.home.path}/lib/node_modules \
      ${config.home.path}/bin/node ${./windows-font.cjs} \
      ${lib.escapeShellArg config.home.sessionVariables.DEFAULT_MONOSPACE_FONT}
  '';
}
