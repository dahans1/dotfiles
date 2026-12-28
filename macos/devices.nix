{ linkDotfile, ... }:

let
  # Karabiner manages its own profile. Enable rules in Complex Modifications.
  cm = ".config/karabiner/assets/complex_modifications";
  ruleFiles = builtins.attrNames (builtins.readDir ./config/karabiner/assets/complex_modifications);
in

{
  home.file = {
    ".config/linearmouse".source = linkDotfile "macos/config/linearmouse";
  }
  // builtins.listToAttrs (
    map (f: {
      name = "${cm}/${f}";
      value.source = linkDotfile "macos/config/karabiner/assets/complex_modifications/${f}";
    }) ruleFiles
  );
}
