let
  font = "iMWritingMono Nerd Font Mono";
in
{
  imports = [
    ../nix/home.nix
    ../nix/development.nix
    ./development.nix
    ../nix/editors.nix
  ];

  fonts.fontconfig.defaultFonts.monospace = [ font ];
}
