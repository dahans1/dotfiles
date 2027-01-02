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
    (import ./sandbox inputs.agent-sandbox)
    ({ pkgs, ... }: {
      nixpkgs.hostPlatform = system;
      nixpkgs.config.allowUnfree = true;
      nix.settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      system.stateVersion = "26.11";

      wsl.defaultUser = username;
      programs.zsh.enable = true;
      users.users.${username}.shell = pkgs.zsh;
      home-manager.users.${username} = import ./home.nix;
    })
  ];
}
