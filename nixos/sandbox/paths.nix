# The names that more than one file here uses. `hm` is the user's Home Manager config.
{ lib, hm }:
let
  inherit (hm) home xdg;
  homeRelative = lib.removePrefix "${home.homeDirectory}/";
  dotfilesHome = "$HOME/.dotfiles/home";
  miseData = "${xdg.dataHome}/mise";
  stateDir = command: "${homeRelative xdg.stateHome}/${command}-sandbox";
  schemaName = "varlock/agents/.env.schema";
in
{
  inherit
    homeRelative
    dotfilesHome
    miseData
    stateDir
    schemaName
    ;
  inState = command: name: "$HOME/${stateDir command}/${name}";
  # ~/.config/mise can hold tokens too, so agents get only the folder in the checkout.
  miseConfig = "${dotfilesHome}/.config/mise";
  miseShims = "${miseData}/shims";
  schema = xdg.configFile.${schemaName}.target;
  dotAgents = ".agents";
}
