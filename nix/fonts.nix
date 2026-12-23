{ lib, pkgs, ... }@args:

let
  # The NL family disables ligatures in every app that uses this font.
  family = "JetBrainsMonoNL Nerd Font Mono";
  isNerdFont = lib.hasInfix " Nerd Font" family;
  isWSL =
    if args ? osConfig then
      args.osConfig.wsl.enable or false
    else
      builtins.getEnv "WSL_DISTRO_NAME" != "";

  # Resolve the package from the same catalog Nixpkgs uses to build Nerd Fonts.
  catalog = lib.importJSON (pkgs.path + "/pkgs/data/fonts/nerd-fonts/manifests/fonts.json");
  stem = lib.removeSuffix "NL" (builtins.head (lib.splitString " Nerd Font" family));
  entry = lib.findSingle (
    font: stem == font.patchedName || stem == "${font.patchedName}Mono"
  ) (throw "Unknown Nerd Font: ${family}") (throw "Ambiguous Nerd Font: ${family}") catalog;
  name = lib.toLower entry.caskName;
  packageName = lib.optionalString (builtins.match "[0-9].*" name != null) "_" + name;
  font = pkgs.nerd-fonts.${packageName};
in
{
  fonts.fontconfig.enable = true;
  fonts.fontconfig.defaultFonts.monospace = [ family ];
  home.packages = lib.optional isNerdFont font;
  home.sessionVariables.DEFAULT_MONOSPACE_FONT = family;
  programs.ghostty.settings.font-family = family;
  programs.zed-editor.userSettings.buffer_font_family = family;

  # Chocolatey uses the upstream archive name and Nerd Fonts release number.
  xdg.configFile."windows/packages.config" = lib.mkIf (isWSL && isNerdFont) {
    text = ''
      <packages>
        <package id="nerd-fonts-${entry.folderName}" version="${font.releaseVersion}" />
      </packages>
    '';
  };
}
