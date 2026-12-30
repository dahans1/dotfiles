{
  flake.modules.homeManager.base =
    { dotfiles, pkgs, ... }:
    let
      json = pkgs.formats.json { };
      flake = "(builtins.getFlake (toString ./.))";
      wsl = "${flake}.nixosConfigurations.wsl";
      mac = "${flake}.darwinConfigurations.mac";

      nixd = {
        nixpkgs.expr = "${if pkgs.stdenv.hostPlatform.isDarwin then mac else wsl}.pkgs";
        options = {
          nixos.expr = "${wsl}.options";
          home-manager.expr = "${flake}.homeConfigurations.linux.options";
          nix-darwin.expr = "${mac}.options";
        };
        formatting.command = [
          "nixfmt"
          "-"
        ];
      };

      zed = {
        languages.Nix.language_servers = [
          "nixd"
          "!nil"
        ];
        lsp.nixd.settings = nixd;
      };

      vscode = {
        "nix.enableLanguageServer" = true;
        "nix.serverPath" = "nixd";
        "nix.serverSettings" = { inherit nixd; };
        "[nix]" = {
          "editor.defaultFormatter" = "jnoortheen.nix-ide";
          "editor.formatOnSave" = true;
        };
      };
    in
    {
      home.packages = [
        pkgs.nixd
        pkgs.nixfmt
      ];

      # Share Zed's server choice while keeping the flake lookups project-local.
      programs.zed-editor.userSettings.languages.Nix = zed.languages.Nix;

      home.file = {
        "${dotfiles}/.zed/settings.json".source = json.generate "zed-settings.json" zed;
        "${dotfiles}/.vscode/settings.json".source = json.generate "vscode-settings.json" vscode;
      };
    };
}
