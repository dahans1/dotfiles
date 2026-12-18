{
  config,
  lib,
  username,
  ...
}:

let
  brew = config.homebrew;
  brewBin = lib.escapeShellArg "${brew.prefix}/bin/brew";
  # Homebrew lists short tokens, including for casks declared with a tap prefix.
  caskNames = map (cask: builtins.baseNameOf cask.name) brew.casks;
in

{
  # Determinate already manages the Nix daemon, so nix-darwin shouldn't.
  nix.enable = false;

  nixpkgs.config.allowUnfree = true;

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

    activationScripts.postActivation.text = lib.mkIf brew.enable ''
      # Activation runs as root. Query Homebrew as its owner, without updating.
      if extraCasks=$(
        export LC_ALL=C
        sudo --user=${lib.escapeShellArg brew.user} --set-home \
          env HOMEBREW_NO_AUTO_UPDATE=1 ${brewBin} list --cask -1 |
          sort -u | comm -23 - <(printf '%s\n' ${lib.escapeShellArgs caskNames} | sort -u)
      ); then
        if [[ -n "$extraCasks" ]]; then
          printf >&2 'warning: Unmanaged Homebrew casks:\n%s\n' "$extraCasks"
          echo >&2 'Consider adding them to homebrew.casks in macos/configuration.nix.'
        fi
      else
        echo >&2 'warning: Could not check installed Homebrew casks. Continuing activation.'
      fi
    '';
  };

  nix-homebrew = {
    enable = true;
    user = username;
  };

  homebrew = {
    enable = true;

    onActivation = {
      # Keep unlisted packages installed. Report extra casks after activation.
      cleanup = "none";
      # `brew update` — refresh catalog
      autoUpdate = true;
      # upgrade outdated brews/casks on rebuild
      # (self-updating casks are skipped; no greedy)
      upgrade = true;
      extraFlags = [ "--force" ];
    };

    # prefer to keep all packages on Nix (home.packages, pinned by flake.lock).
    brews = [ ];

    casks = [
      # Default apps
      "google-chrome"
      "docker-desktop"
      "keybase"
      "linear"
      "slack"

      # Omakase-esque:
      # Provide useful tools; up to the user to extend/personalize.
      "ghostty"
      "karabiner-elements"
      "linearmouse"
      "obsidian"
    ];
  };
}
