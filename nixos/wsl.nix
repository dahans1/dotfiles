{
  config,
  lib,
  pkgs,
  ...
}:
let
  # nix-ld's default libraries do not include the Windows NVML driver.
  nvidiaSmi = pkgs.writeShellScriptBin "nvidia-smi" ''
    exec ${pkgs.stdenv.cc.bintools.dynamicLinker} --library-path /usr/lib/wsl/lib /usr/lib/wsl/lib/nvidia-smi "$@"
  '';

  zed = pkgs.writeShellApplication {
    name = "zed";
    text = ''
      exec Zed.exe --wsl "$USER@$WSL_DISTRO_NAME" "$@"
    '';
  };
in
{
  imports = [ ./services.nix ];

  _module.args.windowsHome = "${config.wsl.wslConf.automount.root}/c/Users/San";

  # Leave the hostname to WSL so it follows the Windows computer name.
  networking.hostName = "";

  # WSL cannot follow the Windows time zone here, because it looks for the zone
  # files in /usr/share/zoneinfo.
  time.timeZone = "America/New_York";

  programs.nix-ld.enable = true;
  wsl = {
    enable = true;
    docker-desktop.enable = true;
    startMenuLaunchers = true;
    useWindowsDriver = true;

    # Zed runs these via wsl.exe --exec for platform detection and extension uploads.
    extraBin = [
      { src = "${pkgs.coreutils}/bin/uname"; }
      { src = "${pkgs.coreutils}/bin/cp"; }
      # Docker Desktop checks its backend socket with this.
      # https://github.com/nix-community/NixOS-WSL/pull/1140
      { src = "${pkgs.coreutils}/bin/test"; }
    ];
  };
  assertions = [
    {
      assertion = lib.count (bin: bin.name == "test") config.wsl.extraBin == 1;
      message = "NixOS-WSL now provides /bin/test. Remove ours and this assertion.";
    }
  ];

  environment = {
    # Prefer the wrapper to WSL's copy on the inherited PATH.
    variables.PATH = lib.mkBefore [ "${nvidiaSmi}/bin" ];
    systemPackages = [
      # keep-sorted start
      nvidiaSmi
      zed
      # keep-sorted end
    ];
  };
}
