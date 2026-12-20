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
        # The pre-commit flake check already runs treefmt on all tracked files.
        flakeCheck = false;
        programs = {
          keep-sorted = {
            enable = true;
            includes = [ "*.nix" ];
          };
          nixfmt.enable = true;
          shfmt.enable = true;
          stylua.enable = true;
        };
        settings.formatter.keep-sorted.options = [
          "--default-options=ignore_prefixes=pkgs.,pkgsUnstable. remove_duplicates=no"
        ];
      };

      pre-commit.settings.hooks = {
        editorconfig-checker.enable = true;
        jscpd = {
          enable = true;
          entry = "${pkgs.callPackage ./jscpd.nix { }}/jscpd";
          # Compare staged code with unchanged files too.
          pass_filenames = false;
          args = [
            "--min-tokens=30"
            "--ignore=**/package-lock.json,**/*.lock"
            "--exit-code=1"
            "."
          ];
        };
        nixf-diagnose.enable = true;
        shellcheck.enable = true;
        statix.enable = true;
        treefmt.enable = true;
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
