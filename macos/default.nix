{
  inputs,
  lib,
  mkHomeArgs,
  ...
}:

let
  hostSystem = "aarch64-darwin";
  sudoUser = builtins.getEnv "SUDO_USER";
  macUser = if sudoUser != "" then sudoUser else builtins.getEnv "USER";

  mkMac =
    username:
    let
      homeDirectory = "/Users/${username}";
    in
    inputs.nix-darwin.lib.darwinSystem {
      specialArgs = { inherit username; };
      modules = [
        ./configuration.nix
        inputs.nix-homebrew.darwinModules.nix-homebrew
        inputs.home-manager.darwinModules.home-manager
        {
          nixpkgs.hostPlatform = hostSystem;
          users.users.${username}.home = homeDirectory;

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = mkHomeArgs hostSystem { inherit username homeDirectory; };
            sharedModules = [ ./home.nix ];
            users.${username} = import ../nix/home.nix;
          };
        }
      ];
    };
in
{
  systems = [ hostSystem ];
  flake.darwinConfigurations.mac =
    assert lib.assertMsg (
      macUser != "" && macUser != "root"
    ) "Use --impure and run the macOS rebuild from your regular account.";
    mkMac macUser;

  perSystem =
    { system, pkgs, ... }:
    lib.mkIf (system == hostSystem) {
      # Force evaluation without building or activating the system.
      checks.darwin = builtins.seq (mkMac "check").system.drvPath pkgs.emptyFile;
    };
}
