# The agent sandbox on WSL

On WSL, `pi`, `claude`, `codex`, and `opencode` each run in [agent-sandbox.nix](https://github.com/archie-judd/agent-sandbox.nix). A command can change the folder that you start it in and its own folders, and it can open websites. It cannot read your SSH keys, `~/.claude`, or the rest of your home folder. Of your Windows files, only `pi` reads one, Zed's database. [The module](default.nix) lists what each command shares.

| Command | Its own folders | Tokens that it can use |
| --- | --- | --- |
| `pi` | `~/.pi`, `~/.config/pirc`, `~/.local/state/pi-sandbox` | Claude, GitHub, Context7 |
| `claude` | `~/.local/state/claude-sandbox` | Claude, GitHub |
| `codex` | `~/.codex`, `~/.local/state/codex-sandbox` | GitHub, Context7 |
| `opencode` | `~/.config/opencode`, `~/.local/share/opencode`, `~/.local/state/opencode`, `~/.local/state/opencode-sandbox` | GitHub, Context7 |

## Set up once

Check that `windowsHome` in [`nixos/wsl.nix`](../wsl.nix) points to your Windows profile. Open Zed Stable on Windows once to create its database. Set your Git identity in `~/.gitconfig`. The commands do not start without that file.

1. Create a [fine-grained GitHub token](https://github.com/settings/personal-access-tokens/new) for the repositories that the agents should change. Give it read and write access to **Contents** and **Pull requests**, and read access to **Actions** and **Commit statuses**. Add **Workflows** only if the agents should change CI.

2. Before you rebuild, quit every running agent, including tmux sessions and Claude background sessions. They keep running without the sandbox. Then:
    - Run `claude setup-token` and keep the token for step 4. After the rebuild, `claude` runs in the sandbox.
    - Run `opencode service stop`.
    - If you have `~/.config/opencode/service.json`, `~/.pi/agent/web-search.json`, or `~/.pi/agent/APPEND_SYSTEM.md`, move it away. The rebuild does not overwrite them. Pi also stops reading `~/.pi/web-search.json`.

3. Rebuild. This also removes you from Nix's `trusted-users`. The commands do not start while you are in that list.

4. Enter the Claude token at the first prompt and the GitHub token at the second. The command adds the two tokens to the end of `~/.config/varlock/agents/.env.local` and keeps the entries that are there. To replace a token later, delete its line first.

    ```sh
    (
      umask 077
      cd "$HOME/.config/varlock/agents" || exit 1
      claude=$(varlock encrypt --key CLAUDE_CODE_OAUTH_TOKEN) &&
        github=$(varlock encrypt --key GH_TOKEN) &&
        printf '\n%s\n%s\n' "$claude" "$github" >> .env.local
    ) && varlock load --path "$HOME/.config/varlock/agents/" # shows masked values
    ```

    `varlock load` reports `CONTEXT7_API_KEY` as missing until you [set up Context7](../../.rulesync/README.md#set-up-context7).

5. On its first start, interactive `claude` ignores the token and shows a login screen. To skip that screen, run this command. It relies on an undocumented flag and does not overwrite an existing file.

    ```sh
    (
      set -C
      umask 077
      mkdir -p "$HOME/.local/state/claude-sandbox/claude" &&
        echo '{"hasCompletedOnboarding":true}' > "$HOME/.local/state/claude-sandbox/claude/.claude.json"
    )
    ```

6. Open a new terminal and run a command at the root of a project.

The sandbox does not check the tokens. If one is missing or wrong, the site rejects the requests. If `claude` ever shows a login screen, do not sign in, because that stores a full login where the agent can read it. Check the token instead.

`pi`, `codex`, and `opencode` keep your sign-ins and past conversations. Each one can read its own, from every project.

## What is different

- An agent sees `.env` files as empty. A `.env` that links to another file in the project stops the launch, and so does a missing shared folder.
- An agent cannot write `.git/config` or Git hooks. A push works but records no upstream.
- Docker and the GPU are out of reach. Run those commands yourself in a normal terminal.
- Connections from inside the sandbox go through a web proxy. SSH does not work, and neither do editor links or sign-in callbacks over localhost. To sign in to Codex again, choose the device code option.
- OpenCode's background service is off. `opencode service set` replaces the file that Nix manages, and the next rebuild then stops.
- Background sessions of an agent end when you exit it.
- Nix sets `web-search.json`, so Pi cannot save web search choices. Changes to the Varlock schema need a rebuild.
- A link in an agent's folder that leads somewhere unshared does not work. The command warns about it when it starts.
- PiRC may list this PC as `sandbox`. To keep its name, set `label` in `~/.config/pirc/host.json`.
- A command takes about a second longer to start, and about 2.5 seconds more for each 100,000 files in the project.

## What it does not stop

- **Changed files:** a script that an agent edits has full access once you run it in a normal terminal. Do not start an agent in `~/.dotfiles`, because your shell runs files from it. Use a worktree.
- **Subfolders:** if you start an agent in a subfolder, it can read the whole repository, including the `.env` files above you.
- **GitHub:** an agent can push to and merge into any branch of the token's repositories. Protect `main` on GitHub.
- **Network:** an agent can send what it reads to any site. The proxy does not cover the direct connection between WSL and Windows.
- **Nix builds:** they run outside the sandbox. A fixed-output build can reach services on this PC, such as PiRC and Ollama, and any port on your local network, without the proxy.
- **Zed:** its database shows Pi the names of your other projects and their unsaved text.
- **Other copies:** only these four commands use the sandbox. An agent that an editor downloads, or one that you install yourself, runs without it. An unsandboxed Codex or OpenCode that reads the same folders also runs what an agent put there.
- **Two agents in one repository:** agent-sandbox.nix 6.4.0 has a bug. When one agent exits, the other can write `.git/objects/info/alternates`, and a launch at that moment can fail. To prevent both, run `touch "$(git rev-parse --git-path objects/info/alternates)"` once in the repository and in each submodule, while no agent runs there. If `git config extensions.worktreeConfig` prints `true`, run only one agent at a time there. The bug then also exposes `config.worktree`, which can make your own Git run an agent's code.

## Switch or remove

The sandbox is this folder, the `agent-sandbox` input in [`flake.nix`](../../flake.nix), one import in [`nixos/default.nix`](../default.nix), and `windowsHome` in [`nixos/wsl.nix`](../wsl.nix). To use another tool, replace `mkSandbox` in the module.

An agent can change what runs when you later start it without the sandbox. Before you remove the sandbox or roll back to a version without it:

1. Check `settings.json`, `mcp.json`, `models.json`, `auth.json`, `extensions`, and `bin` in `~/.pi/agent`, and any `launch` command in `~/.config/pirc/host.json`. Check `config.toml`, `hooks.json`, and `rules/` in `~/.codex`, and the plugins and settings in `~/.config/opencode`.
2. Delete the `CLAUDE_CODE_OAUTH_TOKEN` and `GH_TOKEN` lines from `~/.config/varlock/agents/.env.local`. Otherwise the launch functions pass both tokens to the agents.

Then delete the parts above and rebuild.
