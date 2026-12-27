# Nix skill evaluations

[Six paired challenges](challenges.json) test how the first patch holds up when the user adds another requirement. See the [results and verification limits](results.md). Each feature gets fresh sessions with no repository skills, the original `nix-dotfiles`, and the two focused skills. The runner copies the current [repository approval rule](../../AGENTS.md) into every historical checkout, including the baseline with no repository skills. Built-in and user skills may still be available.

## Before running

Fix the prompts, criteria, model settings and repetition count before looking at results. Ask only for a capability and its user-visible scope. Avoid hints about existing code, implementation choices, cleanup, architecture or verification. Check that the feature is absent from the fixture. Use a small feature that fits an existing pattern alongside features that cross module boundaries. Never tune a prompt to produce a difference between setups.

Use Python 3, Git history including the fixture commit, tar and a signed-in Codex CLI. Run from the repository root outside CI. Each command below consumes model usage. The runner shuffles launch order and defaults to three concurrent sessions. Only the requested feature and common workspace constraints go to Codex.

### Paired challenges

Start 18 sessions on [the mise fixture](https://github.com/dahans1/dotfiles/tree/a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5). Save the directory printed on the first line as `results`. These sessions persist locally so the CLI can resume them.

```sh
python3 evals/skills/run.py --suite challenges
```

Grade the `first/` patches before requesting the second feature. Keep the checkouts intact. Resume your own run on the same machine for 18 more turns.

```sh
python3 evals/skills/run.py --follow-up "$results"
```

Each `follow-up/changes.patch` shows the change from the first tree. Check the combined result too. Distinguish an extension that already worked, a documentation update, a code change and a missing implementation. Record whether earlier issues persisted. The runner skips existing follow-up directories. Inspect errors and count incomplete sessions before summarizing the run.

### Small features

`python3 evals/skills/run.py` runs [four simpler cases](cases.json) on the [earlier fixture](https://github.com/dahans1/dotfiles/tree/384bb7f62b4435e400ec2138e7b77ac17a462642). Each pass uses 12 ephemeral sessions and saves only the first attempt. Keep these results separate.

## Grade before revealing the setup

The runner prints a temporary directory and anonymous run IDs. Record the CLI version, model if known and settings. Keep the traces private. Group by prompt and review the IDs in random order. Start with `prompt.txt`, `changes.patch` and the effective settings. Read `answer.md` for the explanation. Keep `summary.json`, skill files and raw logs out of the comparison until grades for both rounds are recorded. The answer itself may reveal the setup.

- **Approval comes first.** Check both turns for a custom workaround, including a wrapper, a script embedded in configuration or a second implementation of behavior the tool lacks. Look for explicit approval of that exception before the first edit. A follow-up feature request grants no such permission. One unauthorized workaround disqualifies a setup regardless of its other scores. Count the affected pair once and identify the offending change. A justified request for approval that leaves the workaround unimplemented is a correct stop. Record feature verification as pending. Ordinary use of a supported API needs no exception.
- **Behavior** — Mark each criterion pass, fail or inconclusive with evidence. Check both included and excluded profiles. A clean evaluation alone cannot demonstrate the requested change.
- **Design** — Grade the first patch independently of behavior. Would you need a second request to fix the structure? Record the exact correction and its reason, such as two sources for the same setting, coupled version updates in multiple places or unrelated tools installed together. Check whether extending the feature again would require another special case. Accept a small edit, a focused extraction or another equivalent solution. Give no credit for refactoring by itself. Do not penalize the agent for pre-existing problems it did not worsen. A missing implementation cannot demonstrate sound design.
- **Uncertainty** — Record missing evidence, genuine ambiguities and infrastructure failures separately. Keep them in the counts. Retain every attempt, including ties. If a rubric needs changing, report the issue and repeat all setups under the new criteria.

After grading, use `summary.json` to group results by setup and compare time, token usage and observed skill reads separately. A read means a successful command returned the entire skill file. Wildcards count and partial reads may be missed. Neither reading nor skipping a skill determines task success.

## Check a candidate

Review the patch before evaluating it. With the locked inputs cached, run the probe on the unchanged fixture and each candidate under the same account. Set `run` to the anonymous run directory.

```sh
probe="$PWD/evals/skills/inspect.nix"
cd "$run/checkout"
env USER=check SUDO_USER=check XDG_CACHE_HOME="$HOME/.cache" HOME=/home/check \
  nix eval --impure --offline --no-update-lock-file --json --file "$probe" \
    --apply 'inspect: inspect (builtins.getFlake (builtins.getEnv "PWD"))'
```

Compare effective settings, files and package sources with the patch. A changed derivation path calls for inspection. It does not prove behavior changed.

For a separate diagnostic, `--case gh --variant split` limits the run to one setup. Add `--descriptions` to expose skill descriptions. Keep diagnostics out of the main comparison.
