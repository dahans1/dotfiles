{ dotfiles, ... }:

{
  programs.git = {
    enable = true;
    package = null;
    includes = [ { path = "${dotfiles}/home/.gitconfig"; } ];
  };
}
