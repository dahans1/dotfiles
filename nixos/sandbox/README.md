# The agent sandbox on WSL

`pi`, `claude`, and `opencode` always run in [nono](https://nono.sh). An agent can change the folder that you start it in and its own state, and it can open websites. The rest of your home folder is hidden. [Varlock](https://varlock.dev) gives agents placeholders and puts the real secrets into their HTTPS requests. [`agents.nix`](agents.nix) lists what each agent can use.

## Set up a new machine

1. Check that `windowsHome` in [`wsl.nix`](../wsl.nix) is your Windows profile. Open Zed on Windows once, and set your Git identity in `~/.gitconfig`.
2. Run `claude setup-token`. Create a [fine-grained GitHub token](https://github.com/settings/personal-access-tokens/new) with write access to **Contents** and **Pull requests**, and read access to **Actions** and **Commit statuses**. Store both tokens.

    ```sh
    varlock encrypt --key CLAUDE_CODE_OAUTH_TOKEN >> ~/.config/varlock/agents/.env.local
    varlock encrypt --key GH_TOKEN >> ~/.config/varlock/agents/.env.local
    ```

3. Turn off Claude's first login screen, which ignores the token.

    ```sh
    mkdir -p ~/.local/state/claude-sandbox/claude
    (set -C; echo '{"hasCompletedOnboarding":true}' > ~/.local/state/claude-sandbox/claude/.claude.json)
    ```

If `claude` ever shows a login screen, do not sign in. That stores a full login where the agent can read it.

## Give an agent a project's secrets

1. Commit a `.env.schema` in the project. Give each secret an `@proxy` rule and a fake value that looks like the real one.

    ```sh
    # @sensitive
    # @proxy(domain="api.stripe.com")
    # @placeholder="sk_test_demo"
    STRIPE_SECRET_KEY=
    ```

2. Store the value. Run `varlock encrypt --key STRIPE_SECRET_KEY >> .env.local` in your own shell.
3. Start the agent as usual. It runs commands through Varlock, such as `varlock run -- npm test`.

Mark ordinary settings `@sensitive=false`. Mark development values that are not sent over HTTPS, such as a database password, `@proxy=passthrough`. An agent does not start while a required value is missing, and a new worktree has no `.env.local`.

## What to expect

- Start an agent at the top of a checkout or linked worktree. Git does not work from a subfolder.
- `.env` and `.env.local` in that folder are hidden from the agent. Saving one while it runs can end the session.
- With PiRC enabled, Pi cannot start a local server. The other agents can, but your browser cannot reach it.
- Headless Chrome and plain `http://` addresses only work for local pages. Playwright can open websites if you pass the server, user name and password from `HTTPS_PROXY` in its `proxy` option.
- Without `GH_TOKEN`, requests to `github.com` fail.
- SSH, sudo, Docker, the GPU, and editor links do not work. Git uses HTTPS for GitHub.
- `varlock scan` and the pre-push hook fail in `~/.dotfiles`. Push from your own shell.

## Before you remove it

Delete the `CLAUDE_CODE_OAUTH_TOKEN` and `GH_TOKEN` lines from `~/.config/varlock/agents/.env.local`. Otherwise your shell passes both tokens to Pi and OpenCode.
