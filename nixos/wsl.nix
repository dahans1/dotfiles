{ lib, pkgs, ... }:
let
  # nix-ld's default libraries do not include the Windows NVML driver.
  nvidiaSmi = pkgs.writeShellScriptBin "nvidia-smi" ''
    exec ${pkgs.stdenv.cc.bintools.dynamicLinker} --library-path /usr/lib/wsl/lib /usr/lib/wsl/lib/nvidia-smi "$@"
  '';
in
{
  imports = [
    ./services.nix
    ./zed.nix
  ];

  # Leave the hostname to WSL so it follows the Windows computer name.
  networking.hostName = "";

  programs.nix-ld.enable = true;
  wsl = {
    enable = true;
    docker-desktop.enable = true;
    useWindowsDriver = true;
  };

  environment = {
    # Prefer the wrapper to WSL's copy on the inherited PATH.
    variables.PATH = lib.mkBefore [ "${nvidiaSmi}/bin" ];
    systemPackages = [ nvidiaSmi ];
  };
}
