#!/usr/bin/env bash
set -euo pipefail

case "$(uname -s)" in
  Darwin)
    rebuild=(sudo darwin-rebuild switch --impure --flake "$HOME/.dotfiles#mac")
    ;;
  Linux)
    if [[ -e /etc/NIXOS && -n "${WSL_DISTRO_NAME:-}" ]]; then
      rebuild=(sudo nixos-rebuild switch --impure --flake "$HOME/.dotfiles#wsl")
    else
      rebuild=(nix run "$HOME/.dotfiles#home-manager" -- switch --impure --flake "$HOME/.dotfiles#linux")
    fi
    ;;
  *)
    echo "Only macOS and Linux are supported." >&2
    exit 1
    ;;
esac

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
# A checkout already at ~/.dotfiles needs no link.
if [[ ! "$DIR" -ef "$HOME/.dotfiles" ]]; then
  if [[ -e "$HOME/.dotfiles" && ! -L "$HOME/.dotfiles" ]]; then
    echo "A different checkout already exists at ~/.dotfiles" >&2
    exit 1
  fi
  ln -sfn "$DIR" "$HOME/.dotfiles"
fi

# Auto-pull baseline updates for each build.
git -C "$DIR" pull --ff-only 2>/dev/null || echo "skip pull (dirty, offline, or no upstream)"

exec "${rebuild[@]}" "$@"
