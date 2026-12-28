# dotfiles

My [Nix flake](flake.nix) shares a [Home Manager profile](nix/home.nix) and [config files](home/.config/) across macOS, Linux, and WSL.

## Prerequisites

Install [Nix](https://nix.dev/install-nix.html) and enable `nix-command` and `flakes`. Review the profile for your machine:

- [macOS](macos/) on Apple silicon requires [nix-darwin](https://github.com/nix-darwin/nix-darwin) with `darwin-rebuild` on your `PATH`. See the [Homebrew packages](macos/homebrew.nix).
- [Standalone Linux](nix/home.nix) on x86-64 uses Home Manager only.
- [NixOS on WSL](nixos/) on x86-64 uses [NixOS-WSL](https://nix-community.github.io/NixOS-WSL/install.html).

### One-time Windows setup for WSL

Before starting WSL, run this once per Windows user in Windows PowerShell:

```powershell
winget install --id twpayne.chezmoi --exact --source winget --scope user
```

Start WSL from a new Windows terminal so it inherits the updated `PATH`. If WSL was already running, run `wsl --shutdown` first.

## Set up your machine

Clone your fork into `~/.dotfiles`. Check all three profiles without building or activating them:

```sh
cd ~/.dotfiles
nix flake check --all-systems --no-build
```

Back up conflicting files. Keep your Git identity in `~/.gitconfig` and credentials outside the repo.

## Rebuild

On WSL, WinGet installs missing [Windows apps and the font](windows/winget.nix) before chezmoi applies [Windows settings](windows/chezmoi/). WinGet may request elevation.

Check that your branch tracks your fork. The [rebuild script](rebuild.sh) tries `git pull --ff-only` before applying changes. Run it as your regular user:

```sh
./rebuild.sh
```

[Optional agent setup](.rulesync/README.md) · [MIT license](LICENSE)
