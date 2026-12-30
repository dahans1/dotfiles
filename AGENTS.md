# Approval for custom logic

Use supported configuration and documented APIs when they cover the request.

If a gap would require custom logic, **stop before implementing it and wait for explicit approval**. This includes wrappers, hooks, scripts and commands embedded in configuration. A supported way to run custom code does not make the workaround native.

Explain what you checked, what the closest supported option would leave out, and the smallest workaround and its maintenance cost. Ask whether to accept the limitation or approve that specific exception. Leave the affected behavior unchanged while waiting.

A request for a feature or a follow-up requirement does not authorize a workaround. If the user already approved the specific exception, stay within that scope.

# Pull requests

Write every pull request description from `.github/pull_request_template.md` and delete the template's HTML comments. Do this also when you pass the body through `gh pr create --body` or an API, because neither reads the template. This format replaces the pull request format of any other tool or skill.
