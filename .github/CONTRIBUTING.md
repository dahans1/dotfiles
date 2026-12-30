# Contributing

## Commit small changes

Put one change in each commit, and make sure that each commit passes the checks.

Write commit messages as [Conventional Commits](https://www.conventionalcommits.org/), such as `fix(wsl): correct Windows path resolution`. For the scope, name the platform, tool or directory that you changed. Machines set up from this repo reject other commit messages.

## Check your changes

Nix flakes ignore untracked files, so run `git add` on new files first. Then run the checks from the repository root:

```sh
nix flake check --no-update-lock-file
nix develop --no-update-lock-file --command prek run --all-files
```

- The first command evaluates the profiles for your operating system and runs the linters. To evaluate the profiles for every platform, run `nix flake check --all-systems --no-build --no-update-lock-file`.
- The second command adds the duplicate-code and OpenTofu checks. It needs network access and the `jscpd` version from the [mise config](../home/.config/mise/config.toml), which a rebuild installs.

`nix develop` also installs a pre-commit hook that checks the files in each commit.

Evaluation does not show that a change works on a machine. In the pull request, say which platforms you rebuilt and which you did not test.

## Change Nix configuration

- Put a setting in the narrowest module that reaches the platforms that need it. The [profile placement guide](../.agents/skills/nix-profile-placement/SKILL.md) explains how to trace which profiles import a module.
- Prefer a Home Manager, nix-darwin or NixOS option to custom code. The [package integration guide](../.agents/skills/nix-package-integration/SKILL.md) covers new packages and migrations.
- Get approval before you add a wrapper, hook or script. [AGENTS.md](../AGENTS.md) lists what to include in the request.

## Open a pull request

Write the title as a Conventional Commit and fill in the [template](pull_request_template.md). GitHub squashes the pull request into one commit, with the title as its subject and the description as its body. Delete the template comments so that they stay out of the Git history.

To merge, a pull request needs a passing `checks` job, a branch that is up to date with `main`, and no unresolved review threads.
