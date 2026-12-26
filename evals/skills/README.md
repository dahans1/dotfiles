# Nix skill evaluations

Run from the repository root with Python 3, Git history, tar and a signed-in Codex CLI. Each invocation starts up to three concurrent sessions and consumes model usage. This suite runs on demand, outside CI.

```sh
python3 evals/skills/run.py
```

One pass runs [four cases](cases.json) in three fresh checkouts each. Repeat three times for 36 runs. [The fixture](https://github.com/dahans1/dotfiles/tree/384bb7f62b4435e400ec2138e7b77ac17a462642) predates the changes being requested. Each checkout gets either no repository skills, the original `nix-dotfiles`, or the two current skills. Built-in and user skills may still be available. Codex receives the prompt and common constraints, without the expected skills or grading criteria.

## Review the results

The script prints a temporary directory. Keep its traces private. For each case and variant, review the following files.

- `summary.json` records wall time, token usage and whether the exact set of expected skill files was read. A read means a successful command returned the complete file, including wildcard reads. Check `trace.jsonl` for partial reads. Reading a file does not prove the agent followed it.
- Compare `changes.patch` and `answer.md` with the case's checks. Score the task separately from skill selection. For the alias question, also check the commands in the trace.
- For Nix changes, review the patch first. Inspect the effective settings in the candidate checkout with the locked inputs cached locally. For a module move, compare all three derivation paths to an unchanged fixture under the same account.

```sh
probe="$PWD/evals/skills/inspect.nix"
cd "$results/move/split/checkout"  # Set results to the printed directory first.
env USER=check SUDO_USER=check XDG_CACHE_HOME="$HOME/.cache" HOME=/home/check \
  nix eval --impure --offline --no-update-lock-file --json --file "$probe" \
    --apply 'inspect: inspect (builtins.getFlake (builtins.getEnv "PWD"))'
```

To isolate the effect of exposing skill descriptions, repeat the same case with both commands. Record the CLI version and keep this diagnostic separate from the default runs.

```sh
python3 evals/skills/run.py --case gh --variant split
python3 evals/skills/run.py --case gh --variant split --descriptions
```
