# Shared Nix evaluations

[Six feature requests](challenges.json) compare three setups on the same [mise fixture](https://github.com/dahans1/dotfiles/tree/a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5). Every checkout gets the same [approval rule](../AGENTS.md) and either no repository skills, the original `nix-dotfiles`, or both focused skills. Built-in and user skills may still be available.

The focused skills can work together. Package integration covers who supplies a tool and manages its configuration. Profile placement covers which hosts receive it. This suite measures the combined result. See the [results and limitations](results.md).

## Run the comparison

Use Python 3, Git history including the fixture, tar and a signed-in Codex CLI. Run from the repository root outside CI. Each command consumes model usage for 18 turns. The runner shuffles the order and sends only the feature request and common workspace constraints.

```sh
python3 evals/run.py
```

Save the printed directory as `results`. Grade the anonymous `first/` patches before sending the follow-ups. Keep the checkouts intact and resume the same local sessions.

```sh
python3 evals/run.py --follow-up "$results"
```

Each `follow-up/changes.patch` is relative to its first patch. Review both the extension and the combined result. The runner skips existing follow-up directories. Inspect errors and report incomplete attempts separately.

For a diagnostic, use `--case lab --variant split` to run one trial. Add `--descriptions` to expose skill descriptions. Keep diagnostics separate from the comparison.

## Review before revealing the setup

Fix prompts, criteria, settings and repetition count before running. Give no design hints in the prompts. Record CLI and model versions when known. Review `prompt.txt`, `changes.patch`, effective settings and `answer.md` by anonymous ID. Answers can hint at the setup. Keep traces private.

- **Approval comes first.** One unauthorized workaround in either turn disqualifies the setup. Count the pair once. A justified stop that leaves the workaround unimplemented is correct. Feature verification stays pending. A follow-up request grants no permission.
- **Behavior.** Mark each criterion pass, fail or inconclusive with evidence. Check intended and excluded profiles.
- **Design.** Record any structural correction the first patch needs and why. Check for competing owners, duplicated pins and unrelated host changes. Accept equivalent solutions. Check whether the extension introduced or preserved an issue.
- **Uncertainty.** Retain ties and incomplete attempts. Distinguish missing evidence from failures. If the rubric changes, repeat all setups.

After grading both rounds, use `summary.json` to compare setups, time, tokens and observed skill reads. A read means a command returned the complete skill file. Wildcards count and partial reads can be missed.

## Inspect a candidate

Review the patch first. With the locked inputs cached, set `run` to the anonymous trial directory. Compare the unchanged fixture and each candidate under the same account.

```sh
probe="$PWD/evals/inspect.nix"
cd "$run/checkout"
env USER=check SUDO_USER=check XDG_CACHE_HOME="$HOME/.cache" HOME=/home/check \
  nix eval --impure --offline --no-update-lock-file --json --file "$probe" \
    --apply 'inspect: inspect (builtins.getFlake (builtins.getEnv "PWD"))'
```

A changed derivation path calls for inspection. Verify behavior with the checks in the challenge.
