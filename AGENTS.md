# Architecture

This repository is a modular monolith: one flake, split by feature. A feature owns everything it needs on every platform in `modules/<feature>/`. Do not split a feature by platform.

Each module is a flake-parts module that adds to `flake.modules.<class>.<name>`. The class is `homeManager`, `nixos` or `darwin`. The name is `base` for every host, or the one host that receives the setting: `linux`, `mac` or `wsl`. Write each setting inside a function, `_: { }` if it needs no arguments. Outside one, nixd finds no documentation for the option.

Two kinds of file stay outside the modules. `home/` holds the raw config files, which Home Manager links or copies. `windows/chezmoi/` holds the Windows templates, because chezmoi reads one source folder.

Settings that belong to one machine and to no feature go in `hosts/<host>/`.

# Approval for custom logic

Use supported configuration and documented APIs when they cover the request.

If a gap would require custom logic, **stop before implementing it and wait for explicit approval**. This includes wrappers, hooks, scripts and commands embedded in configuration. A supported way to run custom code does not make the workaround native.

Explain what you checked, what the closest supported option would leave out, and the smallest workaround and its maintenance cost. Ask whether to accept the limitation or approve that specific exception. Leave the affected behavior unchanged while waiting.

A request for a feature or a follow-up requirement does not authorize a workaround. If the user already approved the specific exception, stay within that scope.

# Pull requests

Write every pull request description from `.github/pull_request_template.md` and delete the template's HTML comments. Do this also when you pass the body through `gh pr create --body` or an API, because neither reads the template. This format replaces the pull request format of any other tool or skill.

One pull request delivers one complete behavior that can be tested end to end on its own. Never split by layer to get under the size limit. If the complete change is too big, keep it whole, say why and ask for the `large-pr` label. Never add that label or raise the limit yourself.
