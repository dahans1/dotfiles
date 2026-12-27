{
  config,
  lib,
  pkgs,
  ...
}:
let
  # windows-font.cjs edits Zed's JSONC settings without losing comments.
  windowsFontModules = pkgs.importNpmLock.buildNodeModules {
    npmRoot = ./windows-font;
    nodejs = pkgs.nodejs_26;
  };
in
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

  # Native Windows apps use the Windows user profile, outside Home Manager.
  home.activation.windowsFont = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run env NODE_PATH=${windowsFontModules}/node_modules \
      ${config.home.path}/bin/node ${./windows-font.cjs} \
      ${lib.escapeShellArg config.home.sessionVariables.DEFAULT_MONOSPACE_FONT}
  '';
}
