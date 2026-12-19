{
  config,
  dotfiles,
  lib,
  pkgs,
  ...
}:

let
  # Karabiner manages its own profile. Enable rules in Complex Modifications.
  cm = ".config/karabiner/assets/complex_modifications";
  ruleFiles = builtins.attrNames (builtins.readDir ./config/karabiner/assets/complex_modifications);
in

{
  assertions = [
    (lib.hm.assertions.assertPlatform "macos/devices.nix" pkgs lib.platforms.darwin)
  ];

  home.file = {
    ".config/linearmouse".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/macos/config/linearmouse";
  }
  // builtins.listToAttrs (
    map (f: rec {
      name = "${cm}/${f}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/macos/config/karabiner/assets/complex_modifications/${f}";
    }) ruleFiles
  );
}
