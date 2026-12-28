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
  fontPackage = pkgs.nerd-fonts.${font.package};
  # Nerd Fonts names each file after its family, without the spaces.
  fontFiles = "${fontPackage}/share/fonts/*/NerdFonts/*/${
    lib.replaceStrings [ " " ] [ "" ] font.family
  }-*.?tf";

  packages = shared ++ [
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
    profile=$(powershell.exe -NoProfile -Command '[Environment]::GetFolderPath("UserProfile")' | tr -d '\r')
    profile=$(wslpath "''${profile:?}")

    # Overwrite manual edits instead of asking.
    chezmoi apply --force --source ${self}/windows/chezmoi --destination "$profile"

    # Windows lists these per-user fonts after the next sign-in. It locks fonts
    # in use, so each version gets its own folder.
    fonts="$profile/AppData/Local/Microsoft/Windows/Fonts/${fontPackage.name}"
    mkdir -p "$fonts"
    for file in ${fontFiles}; do
      name=$(basename "$file")
      cp --update=none --no-preserve=mode "$file" "$fonts/"
      reg.exe add 'HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts' \
        /v "''${name%.*} (TrueType)" /d "$(wslpath -w "$fonts/$name")" /f >/dev/null
    done

    winget.exe install --no-upgrade ${lib.escapeShellArgs packages}
  '';
}
