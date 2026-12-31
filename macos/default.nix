{
  inputs,
  system,
  homeManagerModule,
}:
username:
inputs.nix-darwin.lib.darwinSystem {
  specialArgs = { inherit inputs username; };
  modules = [
    ./configuration.nix
    inputs.self.modules.darwin.mac
    inputs.nix-homebrew.darwinModules.nix-homebrew
    inputs.home-manager.darwinModules.home-manager
    homeManagerModule
    {
      nixpkgs.hostPlatform = system;
      users.users.${username}.home = "/Users/${username}";
      home-manager.sharedModules = [ ./home.nix ];
      home-manager.users.${username}.imports = [
        ../nix/home.nix
        inputs.self.modules.homeManager.mac
      ];
    }
  ];
}
