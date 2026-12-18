{ inputs, ... }:

{
  imports = [
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks.flakeModule
  ];

  perSystem =
    { config, pkgs, ... }:
    {
      treefmt = {
        projectRootFile = "flake.nix";
        programs.nixfmt.enable = true;
      };

      pre-commit.settings.hooks = {
        statix.enable = true;
        deadnix = {
          enable = true;
          settings.edit = false;
        };
      };

      devShells.default = pkgs.mkShellNoCC {
        packages = [ pkgs.nixfmt ] ++ config.pre-commit.settings.enabledPackages;
        inherit (config.pre-commit) shellHook;
      };
    };
}
