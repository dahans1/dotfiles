{
  inputs,
  system,
  homeManagerModule,
}:
username:
inputs.nixpkgs-linux.lib.nixosSystem {
  modules = [
    inputs.nixos-wsl.nixosModules.default
    inputs.home-manager.nixosModules.home-manager
    homeManagerModule
    ./wsl.nix
    inputs.self.modules.nixos.wsl
    {
      nixpkgs.hostPlatform = system;
      nixpkgs.config.allowUnfree = true;
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      system.stateVersion = "26.11";

      wsl.defaultUser = username;
      home-manager.users.${username}.imports = [
        ./development.nix
        inputs.self.modules.homeManager.wsl
      ];
    }
  ];
}
