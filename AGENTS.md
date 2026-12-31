# Approval for custom logic

Use supported configuration and documented APIs when they cover the request.

If a gap would require custom logic, **stop before implementing it and wait for explicit approval**. This includes wrappers, hooks, scripts and commands embedded in configuration. A supported way to run custom code does not make the workaround native.

Explain what you checked, what the closest supported option would leave out, and the smallest workaround and its maintenance cost. Ask whether to accept the limitation or approve that specific exception. Leave the affected behavior unchanged while waiting.

A request for a feature or a follow-up requirement does not authorize a workaround. If the user already approved the specific exception, stay within that scope.

# Temporary patches

Put an assertion next to every patch that waits for an upstream fix. It must fail once `flake.lock` contains the fix, and its message must say what to remove. `nixos/wsl.nix` has an example.

# Pull requests

Write every pull request description from `.github/pull_request_template.md` and delete the template's HTML comments. Do this also when you pass the body through `gh pr create --body` or an API, because neither reads the template. This format replaces the pull request format of any other tool or skill.

One pull request delivers one complete behavior that can be tested end to end on its own. Never split by layer to get under the size limit. If the complete change is too big, keep it whole, say why and ask for the `large-pr` label. Never add that label or raise the limit yourself.
