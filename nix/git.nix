{
  config,
  dotfiles,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  ghStack = pkgsUnstable.gh-stack;
  extensions = [
    # keep-sorted start
    pkgs.gh-dash
    pkgs.gh-poi
    ghStack
    # keep-sorted end
  ];
in
{
  # Keep gh-stack available as a standalone command and a gh extension.
  home.packages = [
    # keep-sorted start
    pkgsUnstable.gh
    ghStack
    pkgs.pre-commit
    # keep-sorted end
  ];
  home.file.".config/gh/config.yml".source =
    config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/gh/config.yml";

  xdg.dataFile."gh/extensions".source = pkgs.linkFarm "gh-extensions" (
    map (pkg: {
      name = pkg.pname;
      path = "${pkg}/bin";
    }) extensions
  );

  programs.zsh.shellAliases = {
    gs = "gh stack";
    gsr = "gh stack rebase --preserve-dates";
  };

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
