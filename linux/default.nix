{
  inputs,
  lib,
  mkHomeArgs,
  ...
}:

let
  hostSystem = "x86_64-linux";
  pkgs = import inputs.nixpkgs-linux {
    system = hostSystem;
    config.allowUnfree = true;
  };
  mkLinuxHome =
    home:
    inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = mkHomeArgs hostSystem home;
      modules = [
        ../nix/home.nix
        ./home.nix
        { inherit home; }
      ];
    };
in
{
  systems = [ hostSystem ];

  perSystem =
    { system, ... }:
    lib.mkIf (system == hostSystem) {
      _module.args.pkgs = pkgs;

      # Bootstrap the CLI from the same locked input as the Linux profile.
      packages.home-manager = inputs.home-manager.packages.${system}.home-manager;

      # Evaluate a clean account without needing --impure or building packages.
      checks.linux =
        let
          profile = mkLinuxHome {
            username = "check";
            homeDirectory = "/home/check";
          };
        in
        builtins.seq profile.activationPackage.drvPath pkgs.emptyFile;
    };

  flake.homeConfigurations.linux =
    let
      home = {
        username = builtins.getEnv "USER";
        homeDirectory = builtins.getEnv "HOME";
      };
    in
    assert lib.assertMsg (
      home.username != "" && home.homeDirectory != ""
    ) "Use --impure to pass the current Linux USER and HOME to Home Manager.";
    mkLinuxHome home;
}
