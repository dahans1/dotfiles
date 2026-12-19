# dotfiles

My Nix configuration for Apple Silicon Macs and x86-64 Linux, including WSL. All targets use the same [Home Manager modules](nix/home.nix) for Zsh, Git, Neovim, fonts and CLI tools.

## Getting started

Clone your fork into `~/.dotfiles` and enable `nix-command` and `flakes` in [Nix](https://nixos.org/download/). Review the configuration and the Git and platform notes below before the first switch.

After initial setup, run the same command from your regular account.

```sh
cd ~/.dotfiles
./rebuild.sh
```

[rebuild.sh](rebuild.sh) links the checkout at `~/.dotfiles` if necessary and attempts a fast-forward pull before rebuilding. Review incoming changes first.

- [Linux and WSL](#linux-and-wsl) uses standalone Home Manager for Ubuntu and Arch.
- [NixOS on WSL](#nixos-on-wsl) manages the system and includes Home Manager in the rebuild.
- [macOS](#macos) uses nix-darwin, Home Manager and Homebrew.
- [Agent setup](#agent-setup) is optional. Only the agent setup needs a Context7 key.

To customize your fork, edit the [font package](nix/fonts.nix), [shell and Ghostty settings](nix/shell.nix), [Homebrew casks](macos/homebrew.nix) or [macOS defaults](macos/configuration.nix). Keep your Git identity and credentials local.

| Path | Purpose |
| --- | --- |
| [home/](home) | [Git config](home/.gitconfig), GitHub CLI settings, Varlock schema and shell functions |
| [.rulesync/](.rulesync) | Shared MCP servers and custom skills |
| [nix/](nix) | Shared Home Manager modules and optional development tools |
| [macos/](macos/default.nix) | nix-darwin, Homebrew, macOS defaults and [Mac-only Home Manager settings](macos/home.nix) for Karabiner and LinearMouse |
| [linux/](linux/default.nix) | Standalone Home Manager and shared Linux settings |
| [nixos/](nixos/default.nix) | NixOS-WSL system, login shell, GPU and services |
| [checks/](checks/default.nix) | Formatting, linting and the development shell |
| [.vscode/extensions.json](.vscode/extensions.json) | VS Code extension recommendations. Edit this list to change the recommendations. |

## Git setup

On both macOS and Linux, [Home Manager](nix/git.nix) uses `programs.git.includes` to load the [shared Git settings](home/.gitconfig) from `~/.config/git/config`. Git reads your personal `~/.gitconfig` last, so you can override shared defaults there.

New repositories start on `main`. Pulls require a fast-forward by default. Git inherits `EDITOR=nvim` from the shell. Keep your name, email and conditional identity includes in the private file. If a previous setup set `core.editor` there, it overrides the shell editor.

- On a fresh account, run `touch ~/.gitconfig` once before activation. This gives `git config --global` a writable file for your name, email and other personal settings.
- If the previous setup added an `[include]` pointing to `~/.dotfiles/home/.gitconfig`, remove only that entry from `~/.gitconfig` when switching. Otherwise Git reads the shared settings twice.
- If you already maintain `~/.config/git/config`, move your personal settings into `~/.gitconfig` before letting Home Manager manage the XDG file.

### Commit messages

Use [Conventional Commits](https://www.conventionalcommits.org/), for example `fix(git): preserve local overrides` or `feat(api)!: change the response format`. The [pinned validator](home/.config/git/commit-msg.yaml) allows Git merge messages and autosquash prefixes.

Home Manager supplies Git 2.54+ and pre-commit. The [global commit-msg hook](home/.config/git/conventional.gitconfig) runs alongside each repository's own hooks. Keep language-specific checks in the projects that need them. On first use, pre-commit downloads the pinned validator and caches it locally.

For a WSL account without Home Manager, install Git 2.54+ and pre-commit, then run this once with the checkout at `~/.dotfiles`. This enables just the commit check.

```sh
git config --global --add include.path '~/.dotfiles/home/.config/git/conventional.gitconfig'
```

When moving to Home Manager, remove that standalone include from `~/.gitconfig`. Home Manager supplies it through the XDG Git config.

Run `git hook list --show-scope commit-msg` in any repository to check the active hooks. The validator reads only the commit message. The `--all-files` flag prevents pre-commit from stashing unstaged changes at this stage. Local hooks can be bypassed with `--no-verify`. For mandatory enforcement on a shared branch, require a passing commit check in CI.

## Linux and WSL

`./rebuild.sh` runs Home Manager from the repository's `flake.lock` and switches the `#linux` profile for the current account. The flake supplies the Home Manager CLI. The script passes `--impure` so the profile can read `USER` and `HOME`. It manages the Ghostty settings without installing Ghostty or starting a service in WSL.

To evaluate the profile without pulling changes, building packages or activating it, run this from the checkout.

```sh
nix eval --impure --raw .#homeConfigurations.linux.activationPackage.drvPath
```

The script forwards options to Home Manager. Use `./rebuild.sh -n` to preview activation. If existing files conflict, review them first. Use `./rebuild.sh -b before-hm` to move conflicting files to names ending in `.before-hm` on the first switch. Home Manager can replace identical files or links without making a backup.

## NixOS on WSL

On a fresh x86-64 [NixOS-WSL](https://nix-community.github.io/NixOS-WSL/install.html) instance, choose the default user before applying this flake. Follow the upstream [username procedure](https://nix-community.github.io/NixOS-WSL/how-to/change-username.html) for an existing installation. Changing the default user requires a boot rebuild and two restarts of that distro.

Use the intended account for rebuilds. If you need Git for the initial clone, start a temporary shell with `nix --extra-experimental-features 'nix-command flakes' shell github:NixOS/nixpkgs/nixos-26.11#git`. Review the system state version in [nixos/default.nix](nixos/default.nix) before adopting this on an older system.

From the checkout, you can evaluate the system without activating it.

```sh
nix eval --impure --raw .#nixosConfigurations.wsl.config.system.build.toplevel.drvPath
```

On NixOS-WSL, `./rebuild.sh` uses `sudo nixos-rebuild switch --impure --flake "$HOME/.dotfiles#wsl"`. The target reads the invoking account from `SUDO_USER` or `USER` and makes Zsh its login shell. Pure evaluation uses a test account in the flake check. The [WSL home profile](nixos/home.nix) imports the same base as standalone Linux and selects the optional development modules listed below.

- Node 26, npm, Vite+, Pi extensions, Varlock and Rulesync come from Nix. The extra npm tools are pinned in [nix/cli](nix/cli). To update them, refresh the lockfile with `npm install --package-lock-only --ignore-scripts --legacy-peer-deps` in that directory and update `npmDepsHash` using `prefetch-npm-deps package-lock.json`.
- Use `conda-shell` for Miniconda. The first launch initializes a user installation. The .NET SDK and Entity Framework tools target .NET 11.
- The [service configuration](nixos/services.nix) sets the ports and derives the client environment from them. PostgreSQL 19 creates a database and role matching the local username. Use `psql` on port 5435. Ollama uses CUDA and listens on `127.0.0.1:11435`. These ports allow both distributions to run together. No old data is imported.
- [WSL integration](nixos/wsl.nix) enables the Windows GPU driver and the Linux side of Docker Desktop. Enable the distro in Docker Desktop on Windows. The [Zed launcher](nixos/zed.nix) requires `Zed.exe` on the Windows PATH. Keep the remote server build and checksum in sync with the Windows client.
- NixOS enables `nix-ld` with its default libraries for downloaded Linux executables. The Windows driver provides NVML separately, so only `nvidia-smi` gets the WSL driver library path.
- Credentials, project directories, model files, database contents and command history stay outside the repository. Initialize the [agent configuration](#agent-setup) separately after the first switch.

## macOS

The [Mac configuration](macos/default.nix) uses the current account. With `sudo`, it uses the invoking user. This setup assumes Determinate Nix manages the daemon and `darwin-rebuild` is available.

From the checkout, evaluate the system without switching to it.

```sh
nix eval --impure --raw .#darwinConfigurations.mac.system.drvPath
```

Review the [app list](macos/homebrew.nix) and [system defaults](macos/configuration.nix). On macOS, `./rebuild.sh` runs `sudo darwin-rebuild switch --impure --flake ~/.dotfiles#mac`.

Homebrew keeps unlisted packages installed. After each rebuild, a warning lists installed casks missing from `homebrew.casks`. Add any you want to reproduce on another Mac to [homebrew.casks](macos/homebrew.nix). Enable the shared Karabiner rules in Complex Modifications.

## Where changes go

Start with the narrowest module that owns the tool. Put portable Home Manager settings in `nix/` and files they link to in `home/`. Select optional modules in the host profile. Only NixOS-WSL selects the full development environment by default.

| Scope | Module | What belongs here |
| --- | --- | --- |
| All hosts | [Base](nix/home.nix) | Everyday tools including btop, curl, jq and unzip, Neovim, Nix tooling and infrastructure CLIs |
| All hosts | [Git and GitHub](nix/git.nix) | Git includes, hooks, GitHub CLI, its extensions and Zsh shortcuts |
| All hosts | [Shell](nix/shell.nix) and [fonts](nix/fonts.nix) | Zsh, mise, Varlock integration, Ghostty settings and font packages |
| Optional | [Development](nix/development.nix) | C/C++, .NET and Entity Framework, Python, tmux and cloudflared |
| Optional | [Agents](nix/agents.nix) and [npm tools](nix/cli) | Node runtime, Vite+, Rulesync, Varlock, Pi, Codex and OpenCode |
| Optional | [Editors](nix/editors.nix) | Zed extensions, language servers and the managed Neovim entry point |
| Linux | [Linux home](linux/home.nix) and [optional Linux development tools](linux/development.nix) | Linux integration, Miniconda and browser testing |
| NixOS-WSL | [Home profile](nixos/home.nix) and [system](nixos/wsl.nix) | Module selection, Windows integration, [services](nixos/services.nix) and the [Zed bridge](nixos/zed.nix) |
| macOS | [System](macos/configuration.nix), [Homebrew](macos/homebrew.nix) and [devices](macos/devices.nix) | System preferences, casks, Karabiner and LinearMouse |

Declare a Home Manager package once in each profile. The shared configuration checks for repeated package names with the same version and output, including packages contributed by imported modules. Transitive dependencies are outside this check.

[flake-parts](https://flake.parts/) loads the [macOS](macos/default.nix), [standalone Linux](linux/default.nix) and [NixOS-WSL](nixos/default.nix) modules. Both Linux targets use the same pinned package set. The [checks module](checks/default.nix) defines the formatter, development shell and linters once for both systems. Only the Mac module loads nix-darwin and Homebrew. Their inputs stay in the root flake so one lock file pins all dependencies.

## Development checks

| Command | What it does |
| --- | --- |
| `nix fmt` | Formats Nix files with [treefmt-nix](https://github.com/numtide/treefmt-nix) and nixfmt. |
| `nix develop` | Opens the development shell and installs [git-hooks.nix](https://github.com/cachix/git-hooks.nix) hooks for this checkout. Statix and deadnix check staged Nix files without rewriting them. |
| `nix flake check` | Checks formatting and linting and evaluates the current host configuration without activating it. |
| `nix flake check --all-systems --no-build` | Evaluates all three host configurations with test accounts. Skips running the formatter and linters. |

The platform-specific Home Manager modules use `lib.hm.assertions.assertPlatform` to catch imports on the wrong operating system.

## Agent setup

[Rulesync](https://rulesync.dyoshikawa.com/guide/global-mode) reads this checkout and writes to the current user's home. Run it inside WSL for Linux clients. Windows has a separate home.

1. On NixOS-WSL, skip this step. The flake provides both tools. On other hosts, install [Varlock](https://varlock.dev/) and Rulesync with a current Node.js LTS and pnpm. These versions were tested in WSL.

   ```sh
   pnpm add -g --ignore-scripts varlock@1.26.0 rulesync@50.0.0
   ```

2. Home Manager links the Varlock schema and loads the launch functions in Zsh on all three targets. In WSL without Home Manager, run the block below once for Bash. If you use Bash alongside Home Manager, run only the last two lines to load the functions.

   ```sh
   mkdir -p -m 700 "$HOME/.config/varlock/agents"
   ln -s "$HOME/.dotfiles/home/.config/varlock/agents/.env.schema" "$HOME/.config/varlock/agents/.env.schema"
   grep -qF 'varlock/agents/shell.sh' "$HOME/.bashrc" ||
     echo '. "$HOME/.dotfiles/home/.config/varlock/agents/shell.sh"' >> "$HOME/.bashrc"
   ```

3. On each new machine without an existing local key, enter the raw Context7 API key at Varlock's prompt. The encrypted file is local to the device. The command refuses to overwrite an existing file.

   ```sh
   (
     set -C
     umask 077
     cd "$HOME/.config/varlock/agents" || exit 1
     varlock encrypt --key CONTEXT7_API_KEY > .env.local
   )
   ```

4. Open a new shell. Review any existing Pi and OpenCode MCP servers first. Rulesync replaces their server lists, so add any you want to keep to [the shared server list](.rulesync/mcp.jsonc). Only put environment references in Git.

   ```sh
   cd ~/.dotfiles
   rulesync install --frozen
   rulesync generate --dry-run
   rulesync generate
   rulesync generate --check
   ```

Rulesync installs the Context7 skill and configures the Context7 and Notion MCP servers. Authorize Notion in each client as needed. Start `codex`, `opencode` or `pi` as usual from the configured shell. Varlock injects the key into the launched process and its children. For scripts, use `varlock run --inject vars --path "$HOME/.config/varlock/agents/" -- pi mcp list` or substitute another client command.

### Install and share a skill

Codex CLI, OpenCode v2 and Pi read `~/.agents/skills`. A skill placed there by another CLI stays local. To reproduce it on other machines, use [Rulesync's native installer](https://rulesync.dyoshikawa.com/guide/declarative-sources) with the upstream repository and skill name.

```sh
cd ~/.dotfiles
rulesync add owner/repository --skills skill-name
rulesync generate
git diff -- rulesync.jsonc rulesync.lock
```

Commit [rulesync.jsonc](rulesync.jsonc) and [rulesync.lock](rulesync.lock) together. The lockfile pins the upstream revision. The downloaded files in `.rulesync/skills/.curated/` are ignored. For a skill you write yourself, track `.rulesync/skills/<name>/SKILL.md` directly.

### Share an MCP server added in Pi

Edit [the shared list](.rulesync/mcp.jsonc) directly, or import after a global `pi mcp add` **before running generate**. For credentials, use Varlock and Pi's `--bearer-token-env-var NAME`. A literal token in Pi also appears in the import.

```sh
cd ~/.dotfiles
rulesync import --global --targets pi --features mcp
nvim -d .rulesync/mcp.jsonc ~/.rulesync/mcp.jsonc
```

On Rulesync 50.0.0, the import replaces `~/.rulesync/mcp.jsonc` in your home directory. Copy only the new server from the right pane into the checkout on the left. Keep environment references such as `${CONTEXT7_API_KEY}` and review the change before applying it.

```sh
git diff -- .rulesync/mcp.jsonc
rulesync generate --dry-run
rulesync generate
rulesync generate --check
```

Pi keeps direct access to Context7. Native Pi packages and client permissions stay local. `rulesync generate --watch` watches the checkout and cannot import changes made in a client.
