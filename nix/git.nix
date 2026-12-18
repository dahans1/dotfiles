{ dotfiles, pkgs, ... }:

{
  home.packages = [ pkgs.pre-commit ];

  programs.git = {
    enable = true;
    # Git 2.54+ runs configured hooks alongside the repository's own hooks.
    package = pkgs.git;
    includes = [
      { path = "${dotfiles}/home/.gitconfig"; }
      { path = "${dotfiles}/home/.config/git/conventional.gitconfig"; }
    ];
  };
}
