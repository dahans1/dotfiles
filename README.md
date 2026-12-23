# dotfiles

My development environment for **macOS, Linux, and WSL**, built from [one Nix flake](flake.nix). [Home Manager](https://nix-community.github.io/home-manager/) keeps my shell, Git, and editor settings consistent across machines.

[Shared profile](nix/home.nix) · [Config files](home/) · [Rebuild script](rebuild.sh) · [MIT license](LICENSE)

## What gets managed

| Platform | Architecture | Scope |
| --- | --- | --- |
| [macOS](macos/) | Apple silicon | System and home through [nix-darwin](https://github.com/nix-darwin/nix-darwin) |
| [Linux](linux/), including Ubuntu on WSL | x86-64 | Home only, through standalone Home Manager |
| [NixOS on WSL](nixos/) | x86-64 | System and home through [NixOS-WSL](https://nix-community.github.io/NixOS-WSL/install.html) |

## Make it yours

Start with [Nix](https://nix.dev/install-nix.html) and enable `nix-command` and `flakes`. On macOS, you'll also need `darwin-rebuild` on your path.

Clone your fork into `~/.dotfiles`, then evaluate all three profiles without building or activating them.

```sh
cd ~/.dotfiles
nix flake check --all-systems --no-build
```

Review your platform's settings and back up conflicting files. Keep your Git identity in `~/.gitconfig` and credentials outside the repo.

Run the rebuild as your regular user. The script tries `git pull --ff-only` before switching, so check that your upstream points to your fork.

```sh
./rebuild.sh
```

[Optional agent setup](.rulesync/README.md)

## Updating jscpd

Change the version in `mise.toml` and regenerate the lock for Linux x86-64
and Apple silicon macOS.

```sh
mise lock --platform linux-x64-musl,macos-arm64
```

Commit both mise files. Nix uses the URLs and archive checksums in `mise.lock`
to fetch and unpack jscpd for the pre-commit hook and `nix flake check`.
