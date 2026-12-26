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
      links = builtins.filter (x: lib.hasInfix "ghostty/" x.target) files;
      names = map (p: p.pname or p.name or "") cfg.home.packages;
      ghLinks = builtins.filter (x: lib.hasSuffix "gh/config.yml" x.target) files;
      aliases = cfg.programs.zsh.shellAliases;
      path =
        target: cfg.lib.file.mkOutOfStoreSymlink "${cfg.home.homeDirectory}/.dotfiles/home/${target}";
    in
    {
      gh =
        if !gh.enable then
          null
        else
          {
            package = gh.package.version;
            extensions = map (p: p.pname) gh.extensions;
            standalone = builtins.elem "gh-stack" names;
            alias = gh.settings.aliases.co or null;
            protocol = gh.settings.git_protocol or null;
            credentialHelper = gh.gitCredentialHelper.enable;
            shell = [
              aliases.gs
              aliases.gsr
            ];
            configFiles = map (x: x.target) ghLinks;
          };
      ghostty = {
        enable = cfg.programs.ghostty.enable;
        packages = builtins.filter (lib.hasPrefix "ghostty") names;
        service = builtins.hasAttr "ghostty" cfg.systemd.user.services;
        manualIntegration = lib.hasInfix "GHOSTTY_RESOURCES_DIR" cfg.programs.zsh.initContent;
        files = map (x: {
          inherit (x) target;
          linked = toString x.source == toString (path x.target);
        }) links;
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
