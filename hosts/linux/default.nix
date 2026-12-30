{
  inputs,
  pkgs,
  extraSpecialArgs,
}:
account:
inputs.home-manager.lib.homeManagerConfiguration {
  inherit pkgs extraSpecialArgs;
  modules = [
    inputs.self.modules.homeManager.linux
    { home = account; }
  ];
}
