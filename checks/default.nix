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
    ./opentofu.nix
  ];

  perSystem =
    {
      config,
      pkgs,
      inputs',
      ...
    }:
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
      # These need mise or the network, which a Nix build lacks. CI runs them.
      ciHooks =
        jscpdHooks
        ++ [ "zizmor" ]
        ++ lib.filter (lib.hasPrefix "opentofu-") (lib.attrNames config.pre-commit.settings.hooks);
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
          pre-commit = lib.mkForce (
            config.pre-commit.settings.run.overrideAttrs {
              SKIP = lib.concatStringsSep "," ciHooks;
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
        shellcheck.enable = true;
        statix.enable = true;
        treefmt.enable = true;
        typos.enable = true;
        # Searches for the exact Context7 key in the checked-out copy of pushed files.
        varlock-scan = {
          enable = true;
          stages = [ "pre-push" ];
          # Unset, so an exported value cannot replace the stored key.
          entry = ''bash -c 'unset CONTEXT7_API_KEY; exec varlock scan --path "$HOME/.config/varlock/agents/" "$@"' --'';
        };
        zizmor = {
          enable = true;
          stages = [
            "pre-commit"
            "manual"
          ];
        };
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
          pkgs.betterleaks
          inputs'.nixpkgs-unstable.legacyPackages.mise
          pkgs.nixfmt
        ]
        ++ config.pre-commit.settings.enabledPackages;
        inherit (config.pre-commit) shellHook;
      };
    };
}
