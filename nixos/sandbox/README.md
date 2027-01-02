# The Pi sandbox on WSL

On WSL, `pi` runs in [agent-sandbox.nix](https://github.com/archie-judd/agent-sandbox.nix). It can change the folder that you start it in, `~/.pi` and `~/.config/pirc`, and it can open websites. It cannot read your SSH keys or the rest of your home folder. Of your Windows files, it reads only Zed's database. [The module](default.nix) lists what it shares.

## Set up once

Check that `windowsHome` in [`nixos/wsl.nix`](../wsl.nix) points to your Windows profile. Open Zed Stable on Windows once to create its database. Pi also requires `~/.gitconfig` and `~/.agents`. Set your Git identity in `~/.gitconfig`. If you skip Rulesync, run `mkdir -p ~/.agents`.

1. If you have `~/.pi/agent/web-search.json` or `APPEND_SYSTEM.md`, move it away. The rebuild does not overwrite them. Pi also stops reading `~/.pi/web-search.json`.

2. Rebuild. This also removes you from Nix's `trusted-users`. Pi does not start while you are in that list.

3. Create a [fine-grained GitHub token](https://github.com/settings/personal-access-tokens/new) for the repositories that Pi should change. Give it read and write access to **Contents** and **Pull requests**, and read access to **Actions** and **Commit statuses**. Add **Workflows** only if Pi should change CI.

4. Run `claude setup-token`. Then enter each token when prompted below. These commands refuse to overwrite `~/.config/varlock/pi/.env.local`. To retry or replace the tokens, move that file aside and keep it until you verify both new entries.

    ```sh
    (
      set -C
      umask 077
      cd "$HOME/.config/varlock/pi" || exit 1
      { varlock encrypt --key CLAUDE_CODE_OAUTH_TOKEN && varlock encrypt --key GH_TOKEN; } > .env.local
    ) && varlock load --path "$HOME/.config/varlock/pi/" # shows masked values
    ```

5. Open a new terminal and run `pi` at the root of a project.

If a token is missing or unreadable, Pi still starts without a warning, and the site rejects its requests.

Your Codex and Notion sign-ins keep working. Pi can read those two, unlike the Claude, GitHub and Context7 logins. It can also read your past conversations from every project.

## What is different

- Pi sees `.env` files as empty. A `.env` that links to another file in the project stops the launch, and so does a missing shared folder.
- Pi cannot write `.git/config` or Git hooks. A push works but records no upstream.
- Docker, the GPU and programs that run outside the sandbox, such as Ollama, are out of reach. Run those commands yourself in a normal terminal.
- Pi reaches the internet only through a web proxy. SSH does not work, and neither do editor links or sign-in callbacks over localhost. To sign in to Codex again, choose the device code option.
- Nix sets `web-search.json`, so Pi cannot save web search choices. Changes to the Varlock schemas need a rebuild.
- A link in `~/.pi` that leads somewhere unshared does not work. Pi warns about it when it starts.
- PiRC may list this PC as `sandbox`. To keep its name, set `label` in `~/.config/pirc/host.json`.
- Pi takes about a second longer to start, and about 2.5 seconds more for each 100,000 files in the project.

## What it does not stop

- **Changed files:** a script that Pi edits has full access once you run it in a normal terminal. Do not start Pi in `~/.dotfiles`, because your shell runs files from it. Use a worktree.
- **Subfolders:** if you start Pi in a subfolder, it can read the whole repository, including the `.env` files above you.
- **GitHub:** Pi can push to and merge into any branch of the token's repositories. Protect `main` on GitHub.
- **Network:** Pi can send what it reads to any site, and reach devices on your network on ports 80 and 443. The proxy does not cover the direct connection between WSL and Windows.
- **Zed:** its database shows Pi the names of your other projects and their unsaved text.

## Switch or remove

The sandbox is this folder, the `agent-sandbox` input in [`flake.nix`](../../flake.nix), one import in [`nixos/default.nix`](../default.nix), [its Varlock schema](../../home/.config/varlock/pi/.env.schema) and one line in [`.env.schema`](../../.env.schema). To use another tool, replace `mkSandbox` in the module.

Pi can change what a later unsandboxed Pi would run. Before you remove the sandbox or roll back to a version without it, check `~/.pi/agent/settings.json`, `~/.pi/agent/extensions`, `~/.pi/agent/bin` and any `launch` command in `~/.config/pirc/host.json`. Then delete the parts above and rebuild.
