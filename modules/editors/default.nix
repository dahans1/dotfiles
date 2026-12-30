{
  imports = [ ./nixd.nix ];

  flake.modules = {
    homeManager = {
      base =
        { pkgs, ... }:
        {
          home = {
            packages = [ pkgs.neovim ];
            sessionVariables.EDITOR = "nvim";
          };
        };

      wsl =
        { pkgs, ... }:
        {
          # Language servers used by the remote editor.
          home.packages = with pkgs; [
            # keep-sorted start
            bash-language-server
            package-version-server
            tailwindcss-language-server
            vscode-langservers-extracted
            vtsls
            yaml-language-server
            # keep-sorted end
          ];

          programs.zed-editor = {
            enable = true;
            package = null;
            userSettings.format_on_save = "on";
            extensions = [
              # keep-sorted start
              "csharp"
              "dockerfile"
              "emmet"
              "html"
              "nix"
              "svelte"
              "toml"
              # keep-sorted end
            ];
          };

          xdg.configFile."nvim/init.lua".source = ../../home/.config/nvim/init.lua;
        };
    };

    nixos.wsl =
      { pkgs, ... }:
      let
        zed = pkgs.writeShellApplication {
          name = "zed";
          text = ''
            exec Zed.exe --wsl "$USER@$WSL_DISTRO_NAME" "$@"
          '';
        };
      in
      {
        # Zed runs these via wsl.exe --exec for platform detection and extension uploads.
        wsl.extraBin = [
          { src = "${pkgs.coreutils}/bin/uname"; }
          { src = "${pkgs.coreutils}/bin/cp"; }
        ];

        environment.systemPackages = [ zed ];
      };
  };

  windows.packages.winget."ZedIndustries.Zed" = "1.33.0";
}
