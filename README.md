# dotfiles

My development environment for **macOS, Linux, and WSL**, built from [one Nix flake](flake.nix). [Home Manager](https://nix-community.github.io/home-manager/) keeps my shell, Git, and editor settings consistent across machines.

[Shared profile](nix/home.nix) · [Shared apps](nix/apps.nix) · [Config files](home/) · [MIT license](LICENSE)

## What gets managed

| Platform | Architecture | Scope |
| --- | --- | --- |
| [macOS](macos/) | Apple silicon | System, home, and apps through [nix-darwin](https://github.com/nix-darwin/nix-darwin) and Homebrew |
| [Linux](nix/home.nix) | x86-64 | Home and apps through Home Manager |
| [NixOS on WSL](nixos/) | x86-64 | System and home through [NixOS-WSL](https://nix-community.github.io/NixOS-WSL/install.html) |
| [Windows](windows/) | x86-64 | Apps and settings through WinGet and chezmoi, applied from NixOS on WSL |

## Make it yours

Fork the repo, clone it into `~/.dotfiles`, and review your platform's settings. Keep your Git identity in `~/.gitconfig` and credentials outside the repo.

```sh
./bootstrap.sh # once per machine
./rebuild.sh   # after each change
```

The rebuild tries `git pull --ff-only` before switching, so check that your upstream points to your fork. Switching installs the declared mise tools and Pi extensions. Commit any changes under `home/.config/mise/`.

[Optional agent setup](.rulesync/README.md) · [Run Pi in a sandbox on WSL](nixos/sandbox/README.md) · [Control WSL Pi sessions from an iPhone](nixos/pirc/README.md)
