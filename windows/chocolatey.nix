{
  config,
  isWSL,
  lib,
  ...
}:
{
  options.windows.packages = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    description = "Chocolatey package ids to install on the Windows host.";
  };

  config = {
    windows.packages = import ../nix/apps.nix ++ [
      # keep-sorted start
      "chezmoi"
      "wezterm"
      "zed-editor"
      # keep-sorted end
    ];

    # `choco upgrade` manages the versions.
    xdg.configFile."windows/packages.config" = lib.mkIf isWSL {
      text = ''
        <packages>
        ${lib.concatMapStringsSep "\n" (id: "  <package id=\"${id}\" />") config.windows.packages}
        </packages>
      '';
    };
  };
}
