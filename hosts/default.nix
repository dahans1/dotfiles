{ inputs, ... }:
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
    linux = import ./linux {
      inherit inputs;
      pkgs = linuxPkgs;
      extraSpecialArgs = mkHomeArgs linux;
    };
    wsl = import ./wsl {
      inherit inputs homeManagerModule;
      system = linux;
    };
    mac = import ./mac {
      inherit inputs homeManagerModule;
      system = darwin;
    };
  };
in
{
  _module.args = { inherit profiles; };

  perSystem =
    { system, ... }:
    lib.mkMerge [
      (lib.mkIf (system == linux) {
        _module.args.pkgs = linuxPkgs;
        packages = { inherit (inputs.home-manager.packages.${system}) home-manager; };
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
}
