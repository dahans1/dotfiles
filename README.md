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

[home/.config/font.json](home/.config/font.json) holds the font. `family` is the font name. `package` is an attribute name in `pkgs.nerd-fonts`. Change both together, then run `./rebuild.sh`. On WSL this applies to Windows too. The build does not check that the package contains the family.

Home Manager installs the package and sets the family for Fontconfig, Ghostty, and Zed. WezTerm reads the file itself. For a font you install yourself, omit `package`.

### Windows fonts from WSL

Install [Chocolatey](https://chocolatey.org/install) on Windows by hand and make sure `choco.exe` is on your WSL path. Run WSL from a Windows terminal opened as administrator for first installs and when the font package changes. Use your regular Linux account inside WSL.

After a successful WSL rebuild, `./rebuild.sh` installs `~/.config/windows/packages.config` with Chocolatey. The manifest holds [chezmoi](https://www.chezmoi.io/) and the font package. Home Manager takes the font package name from the pinned Nixpkgs. Chocolatey installs its latest release. Use `choco upgrade` to manage updates. Windows and Linux can therefore differ by a release. Chocolatey installs the whole font package, while apps use only the selected family.

Then chezmoi configures Windows from [windows/](windows/). It copies `wezterm.lua` and `font.json` to your Windows profile. It also sets `buffer_font_family` in Zed's settings. When the font changes, Zed's settings file loses its comments and its keys are sorted.

## Windows WezTerm with NixOS-WSL

Install WezTerm and Zed on Windows by hand. Windows WezTerm uses a copy of the shared [Lua configuration](home/.config/wezterm/wezterm.lua). Edits to `wezterm.lua` reach it on the next rebuild. It reads the font name from the copy of [`font.json`](home/.config/font.json). Reopen WezTerm after changing the font. It starts a shell in the `NixOS` distribution.

If you set `WEZTERM_CONFIG_FILE` for an earlier version of this repo, delete it. Otherwise WezTerm ignores the copy.

```sh
reg.exe delete 'HKCU\Environment' /v WEZTERM_CONFIG_FILE /f
```

Then sign out of Windows and back in. Apps can keep the old value until then.
