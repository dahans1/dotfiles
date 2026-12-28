{
  config,
  dotfiles,
  ...
}:

let
  # Karabiner manages its own profile. Enable rules in Complex Modifications.
  cm = ".config/karabiner/assets/complex_modifications";
  ruleFiles = builtins.attrNames (builtins.readDir ./config/karabiner/assets/complex_modifications);
in

{
  home.file = {
    ".config/linearmouse".source =
      config.lib.file.mkOutOfStoreSymlink "${dotfiles}/macos/config/linearmouse";
  }
  // builtins.listToAttrs (
    map (f: {
      name = "${cm}/${f}";
      value.source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/macos/config/karabiner/assets/complex_modifications/${f}";
    }) ruleFiles
  );
}
