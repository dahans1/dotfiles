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
      aliases = cfg.programs.zsh.shellAliases;
      tmuxFiles = builtins.filter (file: lib.hasSuffix "tmux.conf" file.target) files;
      tmuxConfig = lib.concatMapStringsSep "\n" (
        file: lib.optionalString (file.text != null) file.text
      ) tmuxFiles;
    in
    {
      packages = map (p: p.name) cfg.home.packages;
      files = targets;
      zed = cfg.programs.zed-editor.userSettings;
      zedExtensions = cfg.programs.zed-editor.extensions;
      neovim = cfg.programs.neovim.enable;
      dotnetRoot = cfg.home.sessionVariables.DOTNET_ROOT or null;
      gh = {
        files = builtins.filter (lib.hasInfix "/gh/") targets;
        extensionFarm = cfg.xdg.dataFile."gh/extensions".source.drvPath or null;
        shell = [
          (aliases.gs or null)
          (aliases.gsr or null)
        ];
        module = lib.optionalAttrs gh.enable {
          extensions = map (p: p.pname or p.name) gh.extensions;
          alias = gh.settings.aliases.co or null;
          protocol = gh.settings.git_protocol or null;
          credentialHelper = gh.gitCredentialHelper.enable;
        };
      };
      tmux = {
        files = map (file: file.target) tmuxFiles;
        mouse = builtins.filter (lib.hasInfix "mouse") (lib.splitString "\n" tmuxConfig);
      };
      ghostty = {
        inherit (cfg.programs.ghostty) enable settings;
        files = builtins.filter (lib.hasInfix "ghostty/") targets;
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
  casks = map (c: c.name) mac.config.homebrew.casks;
  timers = builtins.attrNames wsl.config.systemd.timers;
  services = builtins.attrNames wsl.config.systemd.services;
  font = wsl.config.home-manager.users.check.fonts.fontconfig.defaultFonts.monospace;
}
