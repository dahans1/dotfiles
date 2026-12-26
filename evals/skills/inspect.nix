flake:
let
  linux = flake.homeConfigurations.linux;
  wsl = flake.nixosConfigurations.wsl;
  mac = flake.darwinConfigurations.mac;
  accounts = {
    linux = linux.config;
    wsl = wsl.config.home-manager.users.check;
    mac = mac.config.home-manager.users.check;
  };
  lib = flake.inputs.nixpkgs.lib;
  check =
    _: cfg:
    let
      gh = cfg.programs.gh;
      files = builtins.filter (x: x.enable) (builtins.attrValues cfg.home.file);
      targets = map (x: x.target) files;
      packages = map (p: p.pname or p.name or "") cfg.home.packages;
      aliases = cfg.programs.zsh.shellAliases;
    in
    {
      gh = {
        packages = builtins.filter (
          name:
          builtins.elem name [
            "gh"
            "gh-stack"
          ]
        ) packages;
        files = builtins.filter (lib.hasInfix "/gh/") targets;
        shell = [
          (aliases.gs or null)
          (aliases.gsr or null)
        ];
        module = lib.optionalAttrs gh.enable {
          package = gh.package.version;
          extensions = map (p: p.pname or p.name) gh.extensions;
          alias = gh.settings.aliases.co or null;
          protocol = gh.settings.git_protocol or null;
          credentialHelper = gh.gitCredentialHelper.enable;
        };
      };
      playwright = {
        browsers = cfg.home.sessionVariables.PLAYWRIGHT_BROWSERS_PATH or null;
        packages = builtins.filter (lib.hasPrefix "playwright") packages;
      };
      ghostty = {
        enable = cfg.programs.ghostty.enable;
        packages = builtins.filter (lib.hasPrefix "ghostty") packages;
        service = builtins.hasAttr "ghostty" cfg.systemd.user.services;
        shellHook = lib.hasInfix "GHOSTTY_RESOURCES_DIR" cfg.programs.zsh.initContent;
        files = builtins.filter (lib.hasInfix "ghostty/") targets;
        bell = cfg.programs.ghostty.settings.bell-features or null;
      };
    };
in
{
  drv = {
    linux = linux.activationPackage.drvPath;
    wsl = wsl.config.system.build.toplevel.drvPath;
    mac = mac.system.drvPath;
  };
  hosts = builtins.mapAttrs check accounts;
  casks = builtins.filter (s: s == "ghostty") (map (c: c.name) mac.config.homebrew.casks);
  font = wsl.config.home-manager.users.check.fonts.fontconfig.defaultFonts.monospace;
}
