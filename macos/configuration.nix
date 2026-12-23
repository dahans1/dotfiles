{ config, username, ... }:
{
  imports = [ ./homebrew.nix ];

  # Determinate already manages the Nix daemon, so nix-darwin shouldn't.
  nix.enable = false;

  nixpkgs.config.allowUnfree = true;

  # Apps opened from Finder inherit their environment from launchd.
  launchd.user.envVariables.DEFAULT_MONOSPACE_FONT =
    config.home-manager.users.${username}.home.sessionVariables.DEFAULT_MONOSPACE_FONT;

  system = {
    primaryUser = username;
    stateVersion = 6;

    defaults = {
      NSGlobalDomain = {
        # better in dark mode ˖ ݁♬⋆.˚𝄞
        AppleInterfaceStyle = "Dark";
        # fast key repeat
        KeyRepeat = 2;
        # short delay before repeat
        InitialKeyRepeat = 15;
        # auto-hide the menu bar
        _HIHideMenuBar = true;
        AppleShowAllExtensions = true;
      };
      dock.autohide = true;
      finder = {
        # list view by default
        FXPreferredViewStyle = "Nlsv";
        # clean desktop
        CreateDesktop = false;
      };
      # tap to click
      trackpad.Clicking = true;
    };
  };
}
