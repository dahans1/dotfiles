# dotfiles

My [Nix flake](flake.nix) shares a [Home Manager profile](nix/home.nix) and [config files](home/.config/) across macOS, Linux, and WSL.

## Prerequisites

Install [Nix](https://nix.dev/install-nix.html) and enable `nix-command` and `flakes`. Review the profile for your machine:

- [macOS](macos/) on Apple silicon requires [nix-darwin](https://github.com/nix-darwin/nix-darwin) with `darwin-rebuild` on your `PATH`. See the [Homebrew packages](macos/homebrew.nix).
- [Standalone Linux](nix/home.nix) on x86-64 uses Home Manager only.
- [NixOS on WSL](nixos/) on x86-64 uses [NixOS-WSL](https://nix-community.github.io/NixOS-WSL/install.html). Install [Chocolatey](https://chocolatey.org/install) on Windows and make sure WSL can find `choco.exe`. The rebuild installs [Windows packages](windows/chocolatey.nix) and applies [Windows settings](windows/chezmoi/).

## Set up your machine

For the first WSL rebuild or when adding Windows packages, start WSL from a Windows terminal opened as administrator. Use your regular Linux account inside WSL.

Clone your fork into `~/.dotfiles`. Check all three profiles without building or activating them:

```sh
cd ~/.dotfiles
nix flake check --all-systems --no-build
```

Back up conflicting files. Keep your Git identity in `~/.gitconfig` and credentials outside the repo.

Check that your branch tracks your fork. The [rebuild script](rebuild.sh) tries `git pull --ff-only` before applying changes. Run it as your regular user:

```sh
./rebuild.sh
```

[Optional agent setup](.rulesync/README.md) · [MIT license](LICENSE)
