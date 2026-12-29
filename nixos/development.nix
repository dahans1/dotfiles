{ pkgs, ... }:
{
  home = {
    packages = with pkgs; [
      # keep-sorted start
      conda
      google-chrome
      playwright-test
      xvfb-run
      # keep-sorted end
    ];
    sessionVariables.PLAYWRIGHT_BROWSERS_PATH = "${pkgs.playwright-driver.browsers}";
  };

  # The Windows SSH agent keeps keys across restarts. A Linux agent loses them.
  programs.git.settings.core.sshCommand = "ssh.exe";
}
