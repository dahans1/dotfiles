# shellcheck shell=sh
if [ -r "$HOME/.config/varlock/agents/.env.local" ]; then
  run_with_agent_env() {
    varlock proxy run --new --inject vars --path "$HOME/.config/varlock/agents/" -- "$@"
  }

  codex() { run_with_agent_env codex "$@"; }
  pi() { run_with_agent_env pi "$@"; }

  # OpenCode's background service outlives the proxy, so it needs the real key.
  opencode() {
    varlock run --inject vars --path "$HOME/.config/varlock/agents/" -- opencode "$@"
  }
fi
