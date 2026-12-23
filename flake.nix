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

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    let
      sudoUser = builtins.getEnv "SUDO_USER";
      systemUser = if sudoUser != "" then sudoUser else builtins.getEnv "USER";

      mkHomeArgs =
        system:
        { username, homeDirectory }:
        {
          inherit username;
          dotfiles = "${homeDirectory}/.dotfiles";
          pkgsUnstable = import inputs.nixpkgs-unstable {
            inherit system;
            config.allowUnfree = true;
          };
        };
    in
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        ./checks
        ./macos
        ./linux
        ./nixos
      ];
      _module.args = { inherit mkHomeArgs systemUser; };
    };
}
