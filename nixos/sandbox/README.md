# The agent sandbox on WSL

`pi`, `claude`, and `opencode` always run in [nono](https://nono.sh). An agent can change the folder that you start it in, that repository's Git data and its own state, and it can open websites. The rest of your home folder is hidden, including your SSH keys and `~/.claude`. [`agents.nix`](agents.nix) lists what each agent shares and which tokens it can use.

## Set up a new machine

1. Check that `windowsHome` in [`wsl.nix`](../wsl.nix) is your Windows profile. Open Zed on Windows once, and set your Git identity in `~/.gitconfig`.
2. Run `claude setup-token`. Create a [fine-grained GitHub token](https://github.com/settings/personal-access-tokens/new) with write access to **Contents** and **Pull requests**, and read access to **Actions** and **Commit statuses**. Store both tokens. Git in an agent signs in with the GitHub one, which Varlock reads.

    ```sh
    varlock encrypt --key CLAUDE_CODE_OAUTH_TOKEN >> ~/.config/varlock/agents/.env.local
    varlock encrypt --key GH_TOKEN >> ~/.config/varlock/agents/.env.local
    ```

3. Turn off Claude's first login screen, which ignores the token. The setting is undocumented. The command does not replace an existing `.claude.json`.

    ```sh
    mkdir -p ~/.local/state/claude-sandbox/claude
    (set -C; echo '{"hasCompletedOnboarding":true}' > ~/.local/state/claude-sandbox/claude/.claude.json)
    ```

If `claude` ever shows a login screen, do not sign in. That stores a full login where the agent can read it.

## What to expect

- Start an agent at the top of a checkout. Git does not work from a subfolder. A linked worktree works, and the main checkout stays hidden.
- Keep secrets out of NixOS and Home Manager session variables. Agents inherit them.
- nono hides existing `.env` and `.env.local` files in the starting folder. It can miss files created later, other `.env.*` files and files in subfolders. Replacing a masked file can end the session.
- Without `GH_TOKEN`, even public requests to `github.com` and `api.github.com` can fail with HTTP 503.
- `varlock scan` fails in `~/.dotfiles`, and so does its pre-push hook. Push from your own shell.
- Tools cannot write elsewhere in your home folder. Their caches are in the agent's state folder.
- With PiRC enabled, Pi cannot start a local server. The other agents have a private loopback that your browser cannot reach.
- Headless Chrome and Playwright's headless shell work.
- Shared memory in `/dev/shm` is private and holds 1 MB.
- Git uses HTTPS for GitHub. SSH, sudo, the GPU, and editor links do not work.

## What it does not stop

- **Changed files.** A script that an agent edits has full access once you run it. Start agents in a worktree instead of `~/.dotfiles`, because your shell runs files from there.
- **Git data.** `.git` is not protected. An agent can edit its hooks and `config`, so your next `git` command can run its code. A linked worktree shares these with the main checkout.
- **GitHub.** An agent can push and merge wherever the token and branch rules allow.
- **Local services.** The proxy blocks `localhost` and `127.x` addresses. Other names for this PC, such as the Windows computer name, can still give agents access to local services.
- **Network.** Agents can send what they read to websites and reach your local network. With PiRC enabled, Pi can also connect directly to any host on the PiRC and proxy ports.
- **Docker.** nono can only mask Docker sockets that exist when the agent starts. If you start Docker later, the agent can get access to the host. Stopping or restarting Docker can end agent sessions.
- **Other processes.** An agent can read their command lines, but not their environment.
- **Nix builds.** They run outside the sandbox and can reach PiRC, Ollama, and your local network.
- **Zed.** Its database shows Pi the names of your other projects and their unsaved text.
- **Other copies.** An agent that an editor downloads runs without the sandbox. If it reads the same folders, it also runs what a sandboxed agent put there.

## Before you remove it

An agent can change what runs when you later start it, or Git, without the sandbox.

1. Check `settings.json`, `mcp.json`, `models.json`, `auth.json`, `extensions`, and `bin` in `~/.pi/agent`, and any `launch` command in `~/.config/pirc/host.json`.
2. Check everything in `~/.config/opencode`.
3. Check `.git/config` and `.git/hooks` in each repository where an agent ran.
4. Delete the `CLAUDE_CODE_OAUTH_TOKEN` and `GH_TOKEN` lines from `~/.config/varlock/agents/.env.local`. Otherwise your shell passes both tokens to Pi and OpenCode.
