flake:
let
  linux = flake.homeConfigurations.linux;
  wsl = flake.nixosConfigurations.wsl;
  mac = flake.darwinConfigurations.mac;
  inspect = cfg: {
    packages = map (p: p.name) cfg.home.packages;
    files = map (f: f.target) (builtins.filter (f: f.enable) (builtins.attrValues cfg.home.file));
    neovim = cfg.programs.neovim.enable;
    zed = cfg.programs.zed-editor.userSettings;
    zedExtensions = cfg.programs.zed-editor.extensions;
  };
in
{
  drv = {
    linux = linux.activationPackage.drvPath;
    wsl = wsl.config.system.build.toplevel.drvPath;
    mac = mac.system.drvPath;
  };
  hosts = {
    linux = inspect linux.config;
    wsl = inspect wsl.config.home-manager.users.check;
    mac = inspect mac.config.home-manager.users.check;
  };
  casks = map (c: c.name) mac.config.homebrew.casks;
  timers = builtins.attrNames wsl.config.systemd.timers;
  services = builtins.attrNames wsl.config.systemd.services;
}
