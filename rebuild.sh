#!/usr/bin/env bash
set -euo pipefail

dotfiles="$HOME/.dotfiles"
checkout="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
if [[ ! "$checkout" -ef "$dotfiles" ]]; then
  echo "Run ./bootstrap.sh first. ~/.dotfiles does not point to this checkout." >&2
  exit 1
fi

# Auto-pull baseline updates for each build.
git -C "$dotfiles" pull --ff-only 2>/dev/null || echo "skip pull (dirty, offline, or no upstream)"

case "$(uname -s)" in
Darwin)
  sudo nix run "$dotfiles#darwin-rebuild" -- switch --impure --flake "$dotfiles#mac" "$@"
  ;;
Linux)
  if [[ -e /etc/NIXOS && -n "${WSL_DISTRO_NAME:-}" ]]; then
    sudo nixos-rebuild switch --impure --flake "$dotfiles#wsl" "$@"
    # Arguments such as --dry-run belong to the switch. Leave Windows alone.
    if [[ $# -eq 0 ]]; then
      nix run "$dotfiles#windows"
    fi
  else
    nix run "$dotfiles#home-manager" -- switch --impure --flake "$dotfiles#linux" "$@"
  fi
  ;;
*)
  echo "Only macOS and Linux are supported." >&2
  exit 1
  ;;
esac
