{
  description = "dotfiles";

  inputs = {
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Keep separate stable channels for the two hosts.
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-linux.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs-linux";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    # These pin the cask versions. nix-homebrew needs both to skip the live API.
    homebrew-core = {
      url = "github:Homebrew/homebrew-core";
      flake = false;
    };
    homebrew-cask = {
      url = "github:Homebrew/homebrew-cask";
      flake = false;
    };

    hermes-agent = {
      url = "github:NousResearch/hermes-agent/v1.1.2";
      inputs.flake-parts.follows = "flake-parts";
      inputs.home-manager.follows = "home-manager";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agent-sandbox = {
      url = "github:archie-judd/agent-sandbox.nix/v6.4.0";
      inputs.nixpkgs.follows = "nixpkgs-linux";
    };
  };

  outputs =
    inputs:
    let
      inherit (inputs.nixpkgs) lib;
      linux = "x86_64-linux";
      darwin = "aarch64-darwin";

      sudoUser = builtins.getEnv "SUDO_USER";
      systemUser = if sudoUser != "" then sudoUser else builtins.getEnv "USER";
      validUser = systemUser != "" && systemUser != "root";
      home = {
        username = builtins.getEnv "USER";
        homeDirectory = builtins.getEnv "HOME";
      };

      linuxPkgs = import inputs.nixpkgs-linux {
        system = linux;
        config.allowUnfree = true;
      };
      # Nixpkgs has no Linux build of these shared apps.
      notOnLinux = [
        # keep-sorted start
        "docker-desktop"
        "linear"
        # keep-sorted end
      ];
      linuxApps = lib.attrVals (lib.subtractLists notOnLinux (import ./nix/apps.nix)) (
        linuxPkgs
        // {
          hermes-desktop = inputs.hermes-agent.packages.${linux}.desktop;
        }
      );
      mkHomeArgs = system: {
        pkgsUnstable = import inputs.nixpkgs-unstable {
          inherit system;
          config.allowUnfree = true;
        };
      };
      homeManagerModule = { pkgs, ... }: {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          extraSpecialArgs = mkHomeArgs pkgs.stdenv.hostPlatform.system;
        };
      };

      profiles = {
        linux =
          account:
          inputs.home-manager.lib.homeManagerConfiguration {
            pkgs = linuxPkgs;
            extraSpecialArgs = mkHomeArgs linux;
            modules = [
              ./nix/home.nix
              { home = account; }
              { home.packages = linuxApps; }
            ];
          };
        wsl = import ./nixos {
          inherit inputs homeManagerModule;
          system = linux;
        };
        mac = import ./macos {
          inherit inputs homeManagerModule;
          system = darwin;
        };
      };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        linux
        darwin
      ];
      imports = [ ./checks ];
      _module.args = { inherit profiles; };

      perSystem =
        { system, ... }:
        lib.mkMerge [
          (lib.mkIf (system == linux) {
            _module.args.pkgs = linuxPkgs;
            packages = {
              inherit (inputs.home-manager.packages.${system}) home-manager;
              windows = import ./windows {
                inherit lib;
                inherit (inputs) self;
                pkgs = linuxPkgs;
              };
            };
          })
          (lib.mkIf (system == darwin) {
            packages = { inherit (inputs.nix-darwin.packages.${system}) darwin-rebuild; };
          })
        ];

      flake = {
        homeConfigurations.linux =
          assert lib.assertMsg (
            home.username != "" && home.homeDirectory != ""
          ) "Use --impure to pass the current Linux USER and HOME to Home Manager.";
          profiles.linux home;

        darwinConfigurations.mac =
          assert lib.assertMsg validUser "Use --impure and run the macOS rebuild from your regular account.";
          profiles.mac systemUser;

        nixosConfigurations = lib.optionalAttrs validUser {
          wsl = profiles.wsl systemUser;
        };
      };
    };
}
