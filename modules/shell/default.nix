{
  flake.modules = {
    homeManager.base =
      {
        config,
        lib,
        linkConfig,
        pkgs,
        ...
      }:
      {
        home = {
          # Node runs the npm tools from mise.
          packages = [ pkgs.nodejs_26 ];
          # Keep mise tools on PATH for processes that don't run `mise activate`.
          sessionPath = [ "${config.xdg.dataHome}/mise/shims" ];
          # A failed download warns instead of failing the switch, which on WSL also
          # runs at boot.
          activation.lockAndInstallMiseTools = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
            mise=${lib.getExe config.programs.mise.package}
            { run $mise -C "$HOME" lock --global && run $mise -C "$HOME" install; } ||
              warnEcho "mise tools not installed; rebuild again when online"
          '';
        };

        xdg.configFile = linkConfig [
          "mise/config.toml"
          # Outside the store, so `mise lock` can update it.
          "mise/mise.lock"
        ];

        programs = {
          mise.enable = true;

          zsh = {
            enable = true;
            # ghost text from history
            autosuggestion.enable = true;
            # commands turn green when valid
            syntaxHighlighting.enable = true;
            shellAliases = {
              ".." = "cd ..";

              # for when bun.lock is the only merge conflict
              bunfix = "rm bun.lock && bun install && git add bun.lock && git rebase --continue";
            };
          };
        };
      };

    nixos.wsl =
      { config, pkgs, ... }:
      {
        programs.zsh.enable = true;
        users.users.${config.wsl.defaultUser}.shell = pkgs.zsh;
      };
  };
}
