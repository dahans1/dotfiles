{
  lib,
  pkgs,
  self,
}:
let
  shared = lib.attrVals (import ../nix/apps.nix) {
    # keep-sorted start
    discord = "Discord.Discord";
    hermes-desktop = "9PMXK8CZC7KR"; # Microsoft Store
    obsidian = "Obsidian.Obsidian";
    # keep-sorted end
  };
  font = lib.importJSON ../home/.config/font.json;
  # WinGet has no other Nerd Font. Map one you install by hand to [ ].
  fonts.jetbrains-mono = [ "DEVCOM.JetBrainsMonoNerdFont" ];

  packages =
    shared
    ++ fonts.${font.package}
    ++ [
      # keep-sorted start
      "Docker.DockerDesktop"
      "LinearOrbit.Linear"
      "wez.wezterm"
      "ZedIndustries.Zed"
      # keep-sorted end
    ];
in
pkgs.writeShellApplication {
  name = "windows-switch";
  runtimeInputs = [ pkgs.chezmoi ];
  text = ''
    # cmd.exe warns on stderr when WSL starts it outside a Windows drive.
    profile=$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r')
    profile=$(wslpath "''${profile:?}")

    # The repo owns these files. Replace manual edits instead of asking.
    chezmoi apply --force --source ${self}/windows/chezmoi --destination "$profile"
    winget.exe install --exact --no-upgrade ${lib.escapeShellArgs packages}
  '';
}
