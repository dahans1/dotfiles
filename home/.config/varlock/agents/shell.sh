# shellcheck shell=sh
# Source from Bash or Zsh. Only agent processes need the decrypted variables.
if [ -r "$HOME/.config/varlock/agents/.env.local" ]; then
  run_with_agent_env() {
    varlock run --inject vars --path "$HOME/.config/varlock/agents/" -- "$@"
  }

  opencode() { run_with_agent_env opencode "$@"; }
  pi() { run_with_agent_env pi "$@"; }
fi
