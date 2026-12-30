{ inputs, lib, ... }:
let
  # Each name is also the app's Homebrew cask.
  apps = {
    # keep-sorted start block=yes
    discord = {
      linux = pkgs: pkgs.discord;
      windows.winget."Discord.Discord" = "1.0.9275";
    };
    docker-desktop = {
      linux = null; # Nixpkgs has no Linux build.
      windows.winget."Docker.DockerDesktop" = "4.103.0";
    };
    hermes-desktop = {
      linux = pkgs: inputs.hermes-agent.packages.${pkgs.stdenv.hostPlatform.system}.desktop;
      windows.msstore."9PMXK8CZC7KR" = null; # The Store picks the version.
    };
    linear = {
      linux = null; # Nixpkgs has no Linux build.
      windows.winget."LinearOrbit.Linear" = "1.32.10";
    };
    obsidian = {
      linux = pkgs: pkgs.obsidian;
      windows.winget."Obsidian.Obsidian" = "1.16.2";
    };
    # keep-sorted end
  };
  onLinux = lib.filter (package: package != null) (lib.mapAttrsToList (_: app: app.linux) apps);
in
{
  flake.modules = {
    homeManager.linux = { pkgs, ... }: { home.packages = map (package: package pkgs) onLinux; };
    nixos.wsl = _: { wsl.docker-desktop.enable = true; };
    darwin.mac = _: {
      homebrew.casks = lib.attrNames apps ++ [
        # keep-sorted start
        "google-chrome"
        "keybase"
        "slack"
        # keep-sorted end
      ];
    };
  };

  windows.packages = lib.mkMerge (lib.mapAttrsToList (_: app: app.windows) apps);
}
