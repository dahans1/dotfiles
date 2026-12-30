{
  flake.modules.homeManager.base =
    {
      config,
      lib,
      pkgs,
      pkgsUnstable,
      ...
    }:
    let
      dotfiles = "${config.home.homeDirectory}/.dotfiles";
      # Compare direct package outputs only. Shared dependencies are expected.
      byOutput = builtins.groupBy (pkg: "${pkg.name}:${pkg.outputName}") config.home.packages;
      duplicates = builtins.filter (group: builtins.length group > 1) (builtins.attrValues byOutput);
    in
    {
      _module.args = {
        inherit dotfiles;
        # Link files in home/.config to the checkout, so edits apply without a rebuild.
        linkConfig =
          paths:
          lib.genAttrs paths (path: {
            source = config.lib.file.mkOutOfStoreSymlink "${dotfiles}/home/.config/${path}";
          });
      };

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
        packages = with pkgs; [
          # keep-sorted start
          btop
          pkgsUnstable.bun
          curl
          pkgsUnstable.google-cloud-sdk
          jq
          pkgsUnstable.tenv
          unzip
          # keep-sorted end
        ];
      };
    };
}
