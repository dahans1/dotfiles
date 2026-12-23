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
        actionlint.enable = true;
        check-case-conflicts.enable = true;
        check-executables-have-shebangs = {
          enable = true;
          stages = [ "pre-commit" ];
        };
        check-json.enable = true;
        check-merge-conflicts = {
          enable = true;
          args = [ "--assume-in-merge" ];
        };
        check-yaml.enable = true;
        deadnix = {
          enable = true;
          settings.edit = false;
        };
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
        luacheck.enable = true;
        nixf-diagnose.enable = true;
        # Plugin and provider downloads need network access outside the Nix sandbox.
        opentofu = {
          enable = true;
          package = pkgs.mise;
          entry = "${pkgs.mise}/bin/mise -C infra/github run check";
          files = "^infra/github/";
          pass_filenames = false;
          stages = [ "pre-push" ];
        };
        shellcheck.enable = true;
        statix.enable = true;
        treefmt.enable = true;
        typos = {
          enable = true;
          settings.config.type.tflint = {
            extend-glob = [ ".tflint.hcl" ];
            extend-ignore-re = [
              "(?s)-----BEGIN PGP PUBLIC KEY BLOCK-----.*?-----END PGP PUBLIC KEY BLOCK-----"
            ];
          };
        };
      };

      devShells.default = pkgs.mkShellNoCC {
        packages = [ pkgs.nixfmt ] ++ config.pre-commit.settings.enabledPackages;
        inherit (config.pre-commit) shellHook;
      };
    };
}
