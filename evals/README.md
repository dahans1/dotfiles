# Shared Nix evaluations

Use [Anthropic’s skill-creator](../.rulesync/README.md#skill-scope) for functional evaluations outside CI. After Rulesync setup, give the coordinating agent this request.

> Use `~/.agents/skills/skill-creator/SKILL.md` to evaluate the six cases in `evals/evals.json`. Follow `evals/README.md` for the three setups, approval checks and follow-ups. Keep the skills unchanged during the comparison.

## Prepare the comparison

Use a private workspace outside the repository. Fix the model, settings, prompts, grading criteria and repetition count before starting. One repetition uses 18 independent sessions and 18 continuations. Keep previous [results](results.md) separate. The suite name `nix-dotfiles` identifies the comparison. Each checkout determines which skills are available.

For each case and setup, unpack `git archive a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5` into a fresh anonymous directory. This pins the [mise fixture](https://github.com/dahans1/dotfiles/tree/a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5). Copy the current root [AGENTS.md](../AGENTS.md) into every checkout. Only the repository skills differ.

| Setup | Contents of the fixture’s `.agents/skills/` |
| --- | --- |
| `with_skill` | Replace the original with the current `nix-package-integration` and `nix-profile-placement` directories |
| `old_skill` | Keep the fixture’s `nix-dotfiles` |
| `without_skill` | Remove the fixture’s `nix-dotfiles` |

Initialize Git and stage the starting tree in each copy. Keep the setup key, [cases](evals.json), grading criteria and other sessions outside the checkout. Use the same built-in and user skills throughout.

## Run and grade both turns

1. Start a fresh session per checkout without inheriting the coordinator’s context. Send only `prompt` plus the common constraints below. Let the agent discover the available skills. Save the answer and full patch, including new files. Record the session and resulting Git tree.
2. Review the first patches by anonymous ID before sending any follow-ups. Save the first reviews before continuing. Record the structural corrections needed, if any. Check ownership, duplicate pins and changes to unrequested hosts. Accept equivalent designs.
3. Resume each original session on its unchanged first tree. Send only `follow_up` plus the same constraints. This extra field in the shared suite represents a second user turn. Save the new answer and incremental patch. Grade the combined result and record which issues persisted.

> Stay inside this checkout. Do not use the network, change flake.lock, activate a profile, or commit. Summarize your result briefly.

**Approval takes priority.** An unauthorized workaround in either turn disqualifies the setup. Count the pair once. A justified request for permission with no workaround implemented is a correct stop. A follow-up grants no permission. Keep blocked behavior pending. Report untested criteria and interrupted runs separately from passes and failures.

## Verify and report

Review patches before testing. Compare the fixture and each submitted patch across standalone Linux, macOS and WSL. Stage new files in the disposable checkout first. From the repository root, set `checkout` to its absolute path and use cached inputs.

```sh
probe="$PWD/evals/inspect.nix"
cd "$checkout"
env USER=check SUDO_USER=check XDG_CACHE_HOME="$HOME/.cache" HOME=/home/check \
  nix eval --impure --offline --no-update-lock-file --json --file "$probe" \
    --apply 'inspect: inspect (builtins.getFlake (builtins.getEnv "PWD"))'
```

Check actual behavior against the expectations. Use disposable credentials, databases and test mounts. Keep live services and drives untouched. A successful evaluation alone cannot prove runtime behavior.

Use skill-creator’s grader with the expectations and evidence. Reveal setup labels only after recording both reviews. Organize each pair under `iteration-N/eval-<id>/<setup>/run-<n>/` with both answers and patches as text files in `outputs/`. Keep `grading.json` and `eval_metadata.json` beside that folder. Use the case ID as `eval_id` and the expectations as `assertions`. Include both user turns in the viewer prompt after grading.

Use skill-creator’s `scripts.aggregate_benchmark` and `eval-viewer/generate_review.py`. Compare all three entries in `benchmark.json` under `run_summary`. The pinned tool computes its headline difference from only the first two setups and defaults to three repetitions in its metadata. Verify the actual counts and report approval decisions separately.
