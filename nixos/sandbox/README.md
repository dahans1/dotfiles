# The agent sandbox on WSL

`pi`, `claude`, `codex`, and `opencode` always run in [agent-sandbox.nix](https://github.com/archie-judd/agent-sandbox.nix). An agent can change the folder that you start it in and its own state, and it can open websites. The rest of your home folder is hidden, including your SSH keys and `~/.claude`. [`agents.nix`](agents.nix) lists what each agent shares and which tokens it can use.

## Set up once

1. Quit every running agent, including those in tmux. They keep running without the sandbox.
2. Run `claude setup-token` and keep the token. Run `opencode service stop`.
3. Move these files away if they exist, because the rebuild does not overwrite them: `~/.config/opencode/service.json`, `~/.pi/agent/web-search.json`, and `~/.pi/agent/APPEND_SYSTEM.md`.
4. Check that `windowsHome` in [`wsl.nix`](../wsl.nix) is your Windows profile. Open Zed on Windows once, and set your Git identity in `~/.gitconfig`. An agent does not start while a file that it shares is missing.
5. Rebuild, then open a new terminal.
6. Create a [fine-grained GitHub token](https://github.com/settings/personal-access-tokens/new) with write access to **Contents** and **Pull requests**, and read access to **Actions** and **Commit statuses**. Store both tokens.

    ```sh
    varlock encrypt --key CLAUDE_CODE_OAUTH_TOKEN >> ~/.config/varlock/agents/.env.local
    varlock encrypt --key GH_TOKEN >> ~/.config/varlock/agents/.env.local
    ```

7. Turn off Claude's first login screen, which ignores the token. The setting is undocumented.

    ```sh
    mkdir -p ~/.local/state/claude-sandbox/claude
    echo '{"hasCompletedOnboarding":true}' > ~/.local/state/claude-sandbox/claude/.claude.json
    ```

If `claude` ever shows a login screen, do not sign in. That stores a full login where the agent can read it.

## What is different

- `.env` files look empty to an agent.
- `git push -u` works but does not record the upstream.
- Docker, the GPU, SSH, and editor links do not work.
- Codex needs the device code option to sign in.
- An agent's background sessions end when you exit it.
- You are no longer in Nix's `trusted-users`.
- PiRC may list this PC as `sandbox`. To keep its name, set `label` in `~/.config/pirc/host.json`.

## What it does not stop

- **Changed files.** A script that an agent edits has full access once you run it. Start agents in a worktree instead of `~/.dotfiles`, because your shell runs files from there.
- **Subfolders.** An agent that you start in a subfolder can read the whole repository, including the `.env` files above it.
- **GitHub.** An agent can push to and merge into any branch of the token's repositories.
- **Network.** An agent can send what it reads to any site. The sandbox does not filter direct connections between WSL and Windows.
- **Nix builds.** They run outside the sandbox and can reach PiRC, Ollama, and your local network.
- **Zed.** Its database shows Pi the names of your other projects and their unsaved text.
- **Other copies.** An agent that an editor downloads runs without the sandbox. If it reads the same folders, it also runs what a sandboxed agent put there.
- **Two agents in one repository.** agent-sandbox.nix 6.4.0 has a bug. When one agent exits, the other can write `.git/objects/info/alternates`, and a launch at that moment can fail. To prevent both, run `touch "$(git rev-parse --git-path objects/info/alternates)"` once in the repository and in each submodule, while no agent runs there. If `git config extensions.worktreeConfig` prints `true`, run only one agent at a time there. The bug then also exposes `config.worktree`, which can make your own Git run an agent's code.

## Before you remove it

An agent can change what runs when you later start it without the sandbox.

1. Check `settings.json`, `mcp.json`, `models.json`, `auth.json`, `extensions`, and `bin` in `~/.pi/agent`, and any `launch` command in `~/.config/pirc/host.json`.
2. Check `config.toml`, `hooks.json`, and `rules/` in `~/.codex`, and everything in `~/.config/opencode`.
3. Delete the `CLAUDE_CODE_OAUTH_TOKEN` and `GH_TOKEN` lines from `~/.config/varlock/agents/.env.local`. Otherwise your shell passes both tokens to Pi, Codex, and OpenCode.
