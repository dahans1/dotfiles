# Agent setup

Run these steps from `~/.dotfiles` after running [`rebuild.sh`](../rebuild.sh). [Rulesync](https://rulesync.dyoshikawa.com/guide/global-mode) writes to the current user's home. Run it inside WSL for Linux clients.

Check that `rulesync` and [Varlock](https://varlock.dev/) are on your path. Switching installs both with mise at the versions in the [mise config](../home/.config/mise/config.toml).

## Skill scope

Rulesync shares Context7 and [Anthropic's skill creator](https://github.com/anthropics/skills/tree/main/skills/skill-creator) across repositories. Codex also ships a skill named `skill-creator`. To select Anthropic's version explicitly, reference `~/.agents/skills/skill-creator/SKILL.md`.

The [Nix skills](../.agents/skills/) belong to this repository. Their [evaluation suite](../evals/) runs separately from Rulesync and CI.

## Set up Context7

If you already have a local key, skip this step. Otherwise, enter it at the prompt. This command refuses to overwrite an existing file.

```sh
(
  set -C
  umask 077
  cd "$HOME/.config/varlock/agents" || exit 1
  varlock encrypt --key CONTEXT7_API_KEY > .env.local
)
```

Open a new Zsh session to load the [launch functions](../home/.config/varlock/agents/shell.sh). They pass the key to the agent processes. Keep the encrypted file local and use only environment references in Git.

## Apply the shared configuration

Review the [client targets](../rulesync.jsonc) and [MCP servers](mcp.jsonc) first. Generation can replace existing server lists. Back up local settings you want to keep.

```sh
cd ~/.dotfiles
rulesync install --frozen
rulesync generate --dry-run
```

If the preview looks right, apply it and verify the result.

```sh
rulesync generate
rulesync generate --check
```

## Share a change

- **Skills** — Use the [Rulesync installer](https://rulesync.dyoshikawa.com/guide/declarative-sources) and commit [the source list](../rulesync.jsonc) and [lockfile](../rulesync.lock) together.
- **MCP servers** — Edit [mcp.jsonc](mcp.jsonc) directly. To bring in a server added through Pi, run `rulesync import --global --targets pi --features mcp` before generating. Review the resulting `~/.rulesync/mcp.jsonc` privately. It can contain literal tokens. Copy only the intended entry and replace secrets with environment references.

Preview and apply the changes again. Changes made directly in a client stay local until you import them or edit the shared files.
