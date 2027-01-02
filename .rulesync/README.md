# Agent setup

[Rulesync](https://rulesync.dyoshikawa.com/guide/global-mode) gives every agent the same [skills](../rulesync.jsonc) and [MCP servers](mcp.jsonc). It can replace an agent's existing server list, so check the preview before you apply it.

```sh
cd ~/.dotfiles
rulesync install
rulesync generate --dry-run
rulesync generate
```

To share a server that you added in Pi, run `rulesync import --global --targets pi --features mcp`. Copy its entry from `~/.rulesync/mcp.jsonc` into [mcp.jsonc](mcp.jsonc), and replace any token with an environment variable.

Codex has its own `skill-creator` skill. To use the shared one, name `~/.agents/skills/skill-creator/SKILL.md`.
