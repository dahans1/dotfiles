{ lib, pkgs, ... }:
let
  # nix-ld's default libraries do not include the Windows NVML driver.
  nvidiaSmi = pkgs.writeShellScriptBin "nvidia-smi" ''
    exec ${pkgs.stdenv.cc.bintools.dynamicLinker} --library-path /usr/lib/wsl/lib /usr/lib/wsl/lib/nvidia-smi "$@"
  '';
in
{
  imports = [ ./services.nix ];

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
  };

  environment = {
    # Prefer the wrapper to WSL's copy on the inherited PATH.
    variables.PATH = lib.mkBefore [ "${nvidiaSmi}/bin" ];
    systemPackages = [ nvidiaSmi ];
  };
}
