{
  lib,
  pkgs,
  self,
}:
let
  shared = lib.attrVals (import ../nix/apps.nix) {
    # keep-sorted start
    discord = "Discord.Discord";
    docker-desktop = "Docker.DockerDesktop";
    hermes-desktop = "9PMXK8CZC7KR"; # Microsoft Store
    linear = "LinearOrbit.Linear";
    obsidian = "Obsidian.Obsidian";
    # keep-sorted end
  };

  packages = shared ++ [
    # keep-sorted start
    "DEVCOM.JetBrainsMonoNerdFont"
    "wez.wezterm"
    "ZedIndustries.Zed"
    # keep-sorted end
  ];
in
pkgs.writeShellApplication {
  name = "windows-switch";
  runtimeInputs = [ pkgs.chezmoi ];
  text = ''
    profile=$(powershell.exe -NoProfile -Command '[Environment]::GetFolderPath("UserProfile")' | tr -d '\r')
    profile=$(wslpath "''${profile:?}")

    # Overwrite manual edits instead of asking.
    chezmoi apply --force --source ${self}/windows/chezmoi --destination "$profile"
    winget.exe install --no-upgrade ${lib.escapeShellArgs packages}
  '';
}
