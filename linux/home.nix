{ lib, pkgs, ... }:

{
  assertions = [
    (lib.hm.assertions.assertPlatform "linux/home.nix" pkgs lib.platforms.linux)
  ];

  # Manage the config without installing a GUI or starting a service in WSL.
  programs.ghostty = {
    enable = true;
    systemd.enable = false;
  };
}
