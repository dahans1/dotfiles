{
  config,
  lib,
  pkgs,
  pkgsUnstable,
  ...
}:
let
  # Compare direct package outputs only. Shared dependencies are expected.
  byOutput = builtins.groupBy (pkg: "${pkg.name}:${pkg.outputName}") config.home.packages;
  duplicates = builtins.filter (group: builtins.length group > 1) (builtins.attrValues byOutput);
in
{
  imports = [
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
      # Everyday tools
      btop
      curl
      jq
      unzip

      # Editor and Nix tooling
      neovim
      nixd
      nixfmt

      # Fast-moving development and infrastructure tools
      pkgsUnstable.bun
      pkgsUnstable.google-cloud-sdk
      pkgsUnstable.tenv
    ];
  };
}
