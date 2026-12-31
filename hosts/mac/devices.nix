{ linkConfig, ... }:
let
  # Karabiner manages its own profile. Enable rules in Complex Modifications.
  rules = "karabiner/assets/complex_modifications";
  ruleFiles = builtins.attrNames (builtins.readDir ../../home/.config/${rules});
in
{
  xdg.configFile = linkConfig ([ "linearmouse" ] ++ map (file: "${rules}/${file}") ruleFiles);
}
