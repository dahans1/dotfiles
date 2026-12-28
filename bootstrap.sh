#!/usr/bin/env bash
# Set up a new machine, then run the first rebuild.
set -euo pipefail

dotfiles="$HOME/.dotfiles"
checkout="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

# Home Manager links config files through this path.
if [[ ! "$checkout" -ef "$dotfiles" ]]; then
  if [[ -e "$dotfiles" && ! -L "$dotfiles" ]]; then
    echo "A different checkout already exists at ~/.dotfiles" >&2
    exit 1
  fi
  ln -sfn "$checkout" "$dotfiles"
fi

if ! command -v nix >/dev/null; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install
  # shellcheck source=/dev/null
  . /nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh
fi

# The first switch installs darwin-rebuild for later rebuilds.
if [[ "$(uname -s)" == Darwin ]] && ! command -v darwin-rebuild >/dev/null; then
  darwin_rebuild=$(nix build --no-link --print-out-paths "$dotfiles#darwin-rebuild")
  export PATH="$darwin_rebuild/bin:$PATH"
fi

exec "$dotfiles/rebuild.sh"
