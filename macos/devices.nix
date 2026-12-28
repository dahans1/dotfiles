{ linkFrom, ... }:
let
  # Karabiner manages its own profile. Enable rules in Complex Modifications.
  rules = "karabiner/assets/complex_modifications";
  ruleFiles = builtins.attrNames (builtins.readDir ./config/${rules});
in
{
  xdg.configFile = linkFrom "macos/config" (
    [ "linearmouse" ] ++ map (file: "${rules}/${file}") ruleFiles
  );
}
