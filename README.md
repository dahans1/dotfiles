# dotfiles

My development environment for **macOS, Linux, and WSL**, built from [one Nix flake](flake.nix). [Home Manager](https://nix-community.github.io/home-manager/) keeps my shell, Git, and editor settings consistent across machines.

[Shared profile](nix/home.nix) · [Config files](home/) · [Rebuild script](rebuild.sh) · [MIT license](LICENSE)

## What gets managed

| Platform | Architecture | Scope |
| --- | --- | --- |
| [macOS](macos/) | Apple silicon | System and home through [nix-darwin](https://github.com/nix-darwin/nix-darwin) |
| [NixOS on WSL](nixos/) | x86-64 | System and home through [NixOS-WSL](https://nix-community.github.io/NixOS-WSL/install.html) |

## Make it yours

Start with [Nix](https://nix.dev/install-nix.html) and enable `nix-command` and `flakes`. On macOS, you'll also need `darwin-rebuild` on your path.

Clone your fork into `~/.dotfiles`, then evaluate all three profiles without building or activating them.

```sh
cd ~/.dotfiles
nix flake check --all-systems --no-build
```

Review your platform's settings and back up conflicting files. Keep your Git identity in `~/.gitconfig` and credentials outside the repo.

Run the rebuild as your regular user. The script tries `git pull --ff-only` before switching, so check that your upstream points to your fork. Switching installs the declared mise tools, and Pi installs its extensions when it next starts. Commit any changes under `home/.config/mise/`.

```sh
./rebuild.sh
```

[Optional agent setup](.rulesync/README.md)

## Monospace font

[home/.config/font.json](home/.config/font.json) holds the font. `family` is the font name. `package` is an attribute name in `pkgs.nerd-fonts`. Change both together, then rebuild. The build does not check that the package contains the family.

Home Manager installs the package and sets the family for Fontconfig, Ghostty, and Zed. WezTerm reads the file itself. For a font you install yourself, omit `package`.

### Windows fonts from WSL

Install [Chocolatey](https://chocolatey.org/install) on Windows and make sure `choco.exe` is on your WSL path. Run WSL from a Windows terminal opened as administrator for the first install and when the font package changes. Use your regular Linux account inside WSL.

After a successful WSL rebuild, `./rebuild.sh` applies `~/.config/windows/packages.config` with Chocolatey. Home Manager takes the package name from the font package in the pinned Nixpkgs. Chocolatey installs its latest release of that package. Use `choco upgrade` to manage updates. Windows and Linux can therefore differ by a release. Chocolatey installs the whole font package, while apps use only the selected family.

Nix does not write Zed's Windows settings. Set `buffer_font_family` there by hand to the same name. Do this once, and again after you change the font.

## Windows WezTerm with NixOS-WSL

Install WezTerm on Windows. From NixOS, point Windows WezTerm at the shared [Lua configuration](home/.config/wezterm/wezterm.lua) once.

```sh
setx.exe WEZTERM_CONFIG_FILE "$(wslpath -w "$HOME/.dotfiles/home/.config/wezterm/wezterm.lua")"
```

WezTerm reads the font name from [`home/.config/font.json`](home/.config/font.json), one folder above its configuration. Reopen WezTerm after changing the font. It starts a shell in the `NixOS` distribution.
