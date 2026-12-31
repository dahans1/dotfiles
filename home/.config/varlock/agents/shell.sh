# shellcheck shell=sh
if [ -r "$HOME/.config/varlock/agents/.env.local" ]; then
  run_with_agent_env() {
    varlock run --inject vars --path "$HOME/.config/varlock/agents/" -- "$@"
  }

  codex() { run_with_agent_env codex "$@"; }
  opencode() { run_with_agent_env opencode "$@"; }
  pi() {
    varlock proxy run --new --inject vars --path "$HOME/.config/varlock/agents/" -- pi "$@"
  }
fi
