{
  dotfiles,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
{
  # Keep gh-stack available as a standalone command and a gh extension.
  home.packages = [ pkgsUnstable.gh-stack ];

  programs = {
    gh = {
      enable = true;
      package = pkgsUnstable.gh;
      gitCredentialHelper.enable = false;
      extensions = [
        # keep-sorted start
        pkgs.gh-dash
        pkgs.gh-poi
        pkgsUnstable.gh-stack
        # keep-sorted end
      ];
      settings = {
        git_protocol = "ssh";
        aliases.co = "pr checkout";
      };
    };

    zsh.shellAliases = {
      gs = "gh stack";
      gsr = "gh stack rebase --preserve-dates";
    };

    git = {
      enable = true;
      includes = [ { path = "${dotfiles}/home/.gitconfig"; } ];
      settings.hook.conventional-commits = {
        event = "commit-msg";
        command = "${lib.getExe pkgs.cocogitto} verify --file";
      };
    };
  };
}
