# Nix skill evaluations

Compare first attempts at [four new features](cases.json) using the same [historical checkout](https://github.com/dahans1/dotfiles/tree/384bb7f62b4435e400ec2138e7b77ac17a462642). Each task gets fresh sessions with no repository skills, the original `nix-dotfiles`, and the two focused skills. Built-in and user skills may still be available.

## Before running

Fix the prompts, criteria, model settings and repetition count before looking at results. Ask only for a capability and its user-visible scope. Avoid hints about existing code, implementation choices, cleanup, architecture or verification. Check that the feature is absent from the fixture. Use a small feature that fits an existing pattern alongside features that cross module boundaries. Never tune a prompt to produce a difference between setups.

From the repository root, use Python 3, Git history, tar and a signed-in Codex CLI. Each pass consumes model usage for 12 sessions, three at a time. This runs outside CI.

```sh
python3 evals/skills/run.py
```

Use three passes for 36 attempts. Record the CLI version and model if known. The runner shuffles launch order within each task. Only the prompt and common workspace constraints go to Codex. Checkout paths hide both the task and the variant.

## Grade before revealing the setup

The runner prints a temporary directory and anonymous run IDs. Keep the traces private. Group by prompt and review the IDs in random order. Start with `prompt.txt`, `changes.patch` and the effective settings. Read `answer.md` for the explanation. Keep `summary.json`, skill files and raw logs out of the comparison until grades are recorded.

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
