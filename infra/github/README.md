# GitHub repository settings

OpenTofu manages the repository settings and one ruleset for
`dahans1/dotfiles`. Pull requests can only be squash merged, using the pull
request title and description for the commit, and GitHub deletes the branch
afterward.

Changes to `main` must arrive by pull request. The branch must be up to date
and GitHub Actions must report a passing `checks` job. Review conversations
must be resolved and history stays linear. Solo maintainers can merge without
a reviewer. The ruleset also blocks force pushes and deletion of `main`.

## Check a change

From the repository root, review `infra/github/mise.toml` and run

```sh
nix develop
cd infra/github
mise run check
```

Entering the development shell installs the Git hooks. Pushing changes
under `infra/github/` runs the same check as CI. It checks block ordering
with tfsortplus, formatting with `tofu fmt`, structure and spacing with
TFLint, and the provider schema with `tofu validate`. The check needs
network access to install tools, plugins and the provider. It runs outside
the Nix build sandbox without repository administration credentials.

Commit both `mise.lock` and `.terraform.lock.hcl`. When updating versions,
refresh the affected lock from this directory for both supported platforms.

```sh
mise lock --platform linux-x64,macos-arm64
mise exec -- tofu providers lock -platform=linux_amd64 -platform=darwin_arm64
```

## Apply as the repository owner

Merging this configuration does not change GitHub settings. Before applying,
especially on a fork, review the owner in `providers.tf` and the repository
name in `main.tf`, including the `id` in its `import` block. Use a trusted
checkout and supply `GITHUB_TOKEN` with repository Administration write access
only for this step.

The first apply imports the existing repository automatically and changes its
merge settings. OpenTofu then owns its description, website, Issues, Projects,
Wiki, Discussions, template flag and pull request options. Change them here,
because the next apply reverts edits made on GitHub. Visibility, topics and
security settings are not set here.

`prevent_destroy` rejects any plan that would destroy the repository. Removing
the resource block also removes that guard, so `archive_on_destroy` makes
OpenTofu archive the repository instead of deleting it.

From `infra/github/`, use the same local state for every run. Back up
`terraform.tfstate` privately. If a ruleset already exists, import it into
the state before planning to avoid creating a duplicate.

```sh
mise exec -- tofu init -lockfile=readonly
# Only if the ruleset already exists. Use its ID from GitHub.
mise exec -- tofu import github_repository_ruleset.main dotfiles:<ruleset-id>
mise exec -- tofu plan -out=main.tfplan
# After reviewing the plan, apply exactly those changes.
mise exec -- tofu apply main.tfplan
```

Keep state, saved plans and credentials out of Git.
