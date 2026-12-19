{ config, pkgs, ... }:
let
  user = config.wsl.defaultUser;
  # The Windows client selects a remote server with its exact build ID.
  version = "1.33.0";
  zedBuild = "${version}+stable.403.3b41dc26161f439597e42a189131869c46775d8c";
  zedArchive = pkgs.fetchurl {
    url = "https://github.com/zed-industries/zed/releases/download/v${version}/zed-remote-server-linux-x86_64.gz";
    sha256 = "baa10cd1a825a65337186d187290afed341ec90362391904b91cb75c41c66f23";
  };
  zedServer = pkgs.runCommand "zed-remote-server-${zedBuild}" { } ''
    ${pkgs.gzip}/bin/gzip -dc ${zedArchive} > "$out"
    chmod +x "$out"
  '';
in
{
  environment.systemPackages = [
    (pkgs.writeShellApplication {
      name = "zed";
      text = ''
        exec Zed.exe --wsl "$USER@$WSL_DISTRO_NAME" "$@"
      '';
    })
  ];
  home-manager.users.${user}.home.file.".zed_server/zed-remote-server-stable-${zedBuild}".source =
    zedServer;
}
