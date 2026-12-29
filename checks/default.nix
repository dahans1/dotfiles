{
  inputs,
  lib,
  profiles,
  ...
}:

{
  imports = [
    inputs.treefmt-nix.flakeModule
    inputs.git-hooks.flakeModule
  ];

  perSystem =
    { config, pkgs, ... }:
    let
      username = "check";
      linuxHome = profiles.linux {
        inherit username;
        homeDirectory = "/home/${username}";
      };
      # Force evaluation of the profile without building or activating it.
      evalProfile = package: builtins.seq package.drvPath pkgs.emptyFile;
      jscpdHooks = [
        "jscpd"
        "jscpd-nix"
      ];
    in
    {
      checks =
        lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
          linux = evalProfile linuxHome.activationPackage;
          wsl = evalProfile (profiles.wsl username).config.system.build.toplevel;
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          darwin = evalProfile (profiles.mac username).system;
        }
        // {
          # mise installs jscpd, which a Nix build can't do. CI runs it separately.
          pre-commit = lib.mkForce (
            config.pre-commit.settings.run.overrideAttrs {
              SKIP = lib.concatStringsSep "," jscpdHooks;
            }
          );
        };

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
        luacheck.enable = true;
        nixf-diagnose.enable = true;
        # Plugin and provider downloads need network access outside the Nix sandbox.
        opentofu = {
          enable = true;
          package = pkgs.mise;
          entry = "${pkgs.mise}/bin/mise -C infra run check";
          files = "^infra/";
          pass_filenames = false;
          stages = [ "pre-push" ];
        };
        shellcheck.enable = true;
        statix.enable = true;
        treefmt.enable = true;
        typos.enable = true;
      }
      # jscpd-nix also catches Nix that differs only in its strings. That setting
      # would flag ordinary JSON, so it gets its own pass.
      // lib.genAttrs jscpdHooks (name: {
        enable = true;
        entry = "jscpd";
        pass_filenames = false;
        args = [
          "--config=checks/${name}.json"
          "--exit-code=1"
          "."
        ];
      });

      devShells.default = pkgs.mkShellNoCC {
        packages = [
          pkgs.mise
          pkgs.nixfmt
        ]
        ++ config.pre-commit.settings.enabledPackages;
        inherit (config.pre-commit) shellHook;
      };
    };
}
