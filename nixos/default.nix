{
  inputs,
  lib,
  mkHomeArgs,
  ...
}:

let
  system = "x86_64-linux";
  sudoUser = builtins.getEnv "SUDO_USER";
  user = if sudoUser != "" then sudoUser else builtins.getEnv "USER";

  mkWsl =
    username:
    inputs.nixpkgs-linux.lib.nixosSystem {
      modules = [
        inputs.nixos-wsl.nixosModules.default
        inputs.home-manager.nixosModules.home-manager
        ./wsl.nix
        ({ config, pkgs, ... }: {
          nixpkgs.hostPlatform = system;
          nixpkgs.config.allowUnfree = true;
          nix.settings.experimental-features = [
            "nix-command"
            "flakes"
          ];
          system.stateVersion = "26.11";

          wsl.defaultUser = username;
          programs = {
            zsh.enable = true;
            ssh = {
              startAgent = true;
              # Cache the key on first use without managing private identities.
              hosts."github.com" = {
                order = 100;
                AddKeysToAgent = true;
              };
            };
          };
          users.users.${username}.shell = pkgs.zsh;

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            extraSpecialArgs = mkHomeArgs system {
              inherit username;
              homeDirectory = config.users.users.${username}.home;
            };
            users.${username} = import ./home.nix;
          };
        })
      ];
    };
in
{
  # Avoid guessing a login name during pure evaluation or a direct root rebuild.
  flake.nixosConfigurations = lib.optionalAttrs (user != "" && user != "root") {
    wsl = mkWsl user;
  };

  perSystem =
    { pkgs, ... }:
    lib.mkIf (pkgs.stdenv.hostPlatform.system == system) {
      checks.wsl = builtins.seq (mkWsl "check").config.system.build.toplevel.drvPath pkgs.emptyFile;
    };
}
