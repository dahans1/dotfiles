{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  dotfiles = "${config.home.homeDirectory}/.dotfiles";
  # Link config files to the checkout, so edits apply without a rebuild.
  linkFrom =
    dir: paths:
    lib.genAttrs paths (path: {
      source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/${dir}/${path}";
    });
  # Compare direct package outputs only. Shared dependencies are expected.
  byOutput = builtins.groupBy (pkg: "${pkg.name}:${pkg.outputName}") config.home.packages;
  duplicates = builtins.filter (group: builtins.length group > 1) (builtins.attrValues byOutput);
in
{
  _module.args = {
    inherit dotfiles linkFrom;
    linkConfig = linkFrom "home/.config";
  };

  imports = [
    ./agents.nix
    ./fonts.nix
    ./git.nix
    ./nixd.nix
    ./shell.nix
  ];

  assertions = [
    {
      assertion = duplicates == [ ];
      message =
        "Repeated Home Manager packages: "
        + lib.concatMapStringsSep ", " (group: (builtins.head group).name) duplicates;
    }
  ];

  home = {
    stateVersion = "26.05";
    sessionVariables.EDITOR = "nvim";
    packages = with pkgs; [
      # keep-sorted start
      btop
      pkgsUnstable.bun
      curl
      pkgsUnstable.google-cloud-sdk
      jq
      neovim
      nixd
      nixfmt
      pkgsUnstable.tenv
      unzip
      # keep-sorted end
    ];
  };
}
