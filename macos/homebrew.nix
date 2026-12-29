{
  config,
  inputs,
  lib,
  username,
  ...
}:
let
  brew = config.homebrew;
  brewBin = lib.escapeShellArg "${brew.prefix}/bin/brew";
  # Homebrew lists short tokens, including for casks declared with a tap prefix.
  caskNames = map (cask: baseNameOf cask.name) brew.casks;
in
{
  system.activationScripts.postActivation.text = lib.mkIf brew.enable ''
    # Activation runs as root. Query Homebrew as its owner, without updating.
    if extraCasks=$(
      export LC_ALL=C
      sudo --user=${lib.escapeShellArg brew.user} --set-home \
        env HOMEBREW_NO_AUTO_UPDATE=1 ${brewBin} list --cask -1 |
        sort -u | comm -23 - <(printf '%s\n' ${lib.escapeShellArgs caskNames} | sort -u)
    ); then
      if [[ -n "$extraCasks" ]]; then
        printf >&2 'warning: Unmanaged Homebrew casks:\n%s\n' "$extraCasks"
        echo >&2 'Consider adding them to homebrew.casks in macos/homebrew.nix.'
      fi
    else
      echo >&2 'warning: Could not check installed Homebrew casks. Continuing activation.'
    fi
  '';

  nix-homebrew = {
    enable = true;
    user = username;
    taps = {
      "homebrew/homebrew-cask" = inputs.homebrew-cask;
      "homebrew/homebrew-core" = inputs.homebrew-core;
    };
  };

  homebrew = {
    enable = true;

    onActivation = {
      # Keep unlisted packages installed. Report extra casks after activation.
      cleanup = "none";
      # flake.lock pins the catalog.
      autoUpdate = false;
      # upgrade outdated brews/casks on rebuild
      # (self-updating casks are skipped; no greedy)
      upgrade = true;
      extraFlags = [ "--force" ];
    };

    # prefer to keep all packages on Nix (home.packages, pinned by flake.lock).
    brews = [ ];

    casks = import ../nix/apps.nix ++ [
      # keep-sorted start
      "ghostty"
      "google-chrome"
      "karabiner-elements"
      "keybase"
      "linearmouse"
      "slack"
      # keep-sorted end
    ];
  };
}
