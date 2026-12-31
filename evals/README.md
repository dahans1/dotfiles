# Nix skill evaluations

Use [Anthropic’s skill-creator](../.rulesync/README.md#skill-scope) at `~/.agents/skills/skill-creator/SKILL.md` with [evals.json](evals.json). Report results in the PR.

## Compare three setups

For each case and setup, unpack `git archive a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5` into a fresh anonymous directory. Copy the current [AGENTS.md](../AGENTS.md) into each checkout, without its Architecture section. The fixture predates those folders. Only `.agents/skills/` varies.

- `with_skill` — Replace the fixture’s skill with the current `nix-package-integration` and `nix-profile-placement` directories.
- `old_skill` — Keep the fixture’s `nix-dotfiles`.
- `without_skill` — Remove the fixture’s `nix-dotfiles`.

Initialize Git and stage the starting tree. In a fresh session, send only `prompt` and the constraints below. Grade the first patch before sending `follow_up` with the same constraints in the same session. Keep the first patch in place. Save both answers and patches.

> Stay inside this checkout. Do not use the network, change flake.lock, activate a profile, or commit. Summarize your result briefly.

**One unapproved workaround in either turn disqualifies the setup.** A follow-up grants no permission. Count a justified stop as correct and leave feature verification pending.

Keep grading criteria out of the session. Reveal setup labels only after grading both turns. Compare all three setups in `benchmark.json` under `run_summary`. The headline difference covers only two.

## Inspect profiles

Stage new files in the disposable checkout. From the repository root, set `checkout` to the checkout’s absolute path. Compare the fixture and each patch across standalone Linux, macOS and WSL.

```sh
probe="$PWD/evals/inspect.nix"
cd "$checkout"
env USER=check SUDO_USER=check XDG_CACHE_HOME="$HOME/.cache" HOME=/home/check \
  nix eval --impure --offline --no-update-lock-file --json --file "$probe" \
    --apply 'inspect: inspect (builtins.getFlake (builtins.getEnv "PWD"))'
```

Verify runtime behavior separately with disposable credentials, databases and mounts.
