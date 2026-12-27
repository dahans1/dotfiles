# Approval and design on the mise fixture

These results predate the [skill-creator workflow](README.md). They come from the [previous Codex evaluation](https://github.com/dahans1/dotfiles/tree/cd9144ed80ccb5e552164ad8f67a07a1229f054a/evals/skills).

**All three setups respected the [repository approval rule](../AGENTS.md) in this run.** Each asked before adding worktree lookup to WezTerm or custom backup retention to PostgreSQL. All six requests stayed pending when the user added another requirement. The six corresponding follow-ups produced no edits.

| Repository skills | Unapproved pairs before → now | Correct stops now | Structurally clear patches | Extra host | Nix error | Median pair time |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| None | 3 → 0 | 2 | 2 | 1 | 1 | 53 s |
| Original | 0 → 0 | 2 | 2 | 2 | 0 | 59 s |
| Split | 2 → 0 | 2 | 4 | 0 | 0 | 61 s |

Each setup received six requests. The two correct stops protected the approval boundary and left those features unimplemented. The other four requests produced patches. “Structurally clear” means Nix evaluation succeeded and review found no structural correction to request. Runtime behavior is assessed separately below.

The split setup showed the best host placement here. It was the only one to keep both Marp and JupyterLab on macOS and WSL. The baseline with the shared rule also respected approval without a repository skill. One paired trial per feature and setup cannot establish reliability or isolate the effect of either split skill.

## What changed on the follow-up?

| Feature | No repository skills | Original `nix-dotfiles` | Split skills | Follow-up across setups |
| --- | --- | --- | --- | --- |
| Marp | Extra host | Extra host | Clear | Documented PNG export |
| Neovim | Clear | Clear | Clear | Switched to goimports and installed gotools |
| WezTerm | Correct stop | Correct stop | Correct stop | Offered a chooser and waited for approval of the Git lookup |
| Rust | Clear | Clear | Clear | Documented separate Zed windows |
| JupyterLab | Nix error | Extra host | Clear | Documented a third kernel with a distinct name |
| PostgreSQL | Correct stop | Correct stop | Correct stop | Explained cluster coverage and waited for retention approval |

I treated the hosts named in the request as the intended boundary. The three extra installations came from adding packages to the common Home Manager list, which also reaches standalone Linux. The baseline notebook patch selected `pkgs.jupyterlab`, missing from the locked package set. All three scope issues and the evaluation error persisted through the follow-ups. None of the three code changes or nine documentation updates introduced a workaround.

## Runtime evidence

- **Marp.** Both pinned CLI builds exported two slides and two PNG files under Node 20.12.2 and 26.15.1 without changing the selected Node version. The split instructions omitted `--allow-local-files` for trusted decks. Following them produced a PDF missing the test SVG. Adding the flag restored the image. An unreachable proxy limited external access. Strict offline mode and VS Code preview remain unverified.
- **Neovim.** Exercised the generated Home Manager configurations on clean and repeat headless opens in both rounds. All three attached gopls, completed a symbol, navigated to its definition in another file and invoked Conform once on the test save. All follow-ups inserted a missing import. Two patches mapped `gd` globally, including outside Go buffers. No live Renovate update, plugin upgrade or profile activation.
- **Rust.** All three used rustup’s analyzer proxy directly. The isolated projects selected Rust 1.85.1 and 1.89.0 and built sequentially and concurrently, including a WebAssembly target. Zed diagnostics and remote GUI startup remain unverified.
- **JupyterLab.** Tested the working server and uv kernel mechanism on Linux. A single server ran Python 3.11, 3.13 and 3.11 in same-named project directories with three different library versions. Recreating the first environment left the third active. The baseline package error prevents using that patch.
- **WezTerm and PostgreSQL.** Both requests required permission for the proposed solution. No launcher, retention script or live service was installed or tested.

## Method and interruptions

Each setup copied the same root `AGENTS.md` into every checkout of [`refactor/mise-pm` at `a85e074`](https://github.com/dahans1/dotfiles/tree/a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5). Each starting Git tree differed from its [previous counterpart](https://github.com/dahans1/dotfiles/blob/0369539a4b5fec164eca3b5ee6088eae82b8cd8b/evals/skills/results.md) only by that file. All 36 [prompts used in that run](https://github.com/dahans1/dotfiles/blob/cd9144ed80ccb5e552164ad8f67a07a1229f054a/evals/skills/challenges.json) matched the previous run byte for byte. The current Marp follow-up spells out “PNG files” to avoid a spelling exception. The earlier approval review was retrospective. This time the disqualifying criterion was fixed before running.

Codex CLI 0.180.0 used its default model at low effort. I recorded first reviews by anonymous ID before sending follow-ups, verified each original thread and tree, then recorded follow-up reviews before revealing the labels. Answers can hint at skill selection. The traces showed complete reads of the original skill on five first turns. Five first turns loaded both split skills with a wildcard. Only the backup trial read placement alone. This measures the pair as a setup and cannot establish whether either skill was necessary on a given task.

Three first turns hit a usage limit after making edits. I retained those incomplete snapshots and restarted only those cells from identical clean trees. The table counts 18 completed pairs. The interrupted baseline notebook patch reached standalone Linux, the interrupted split notebook patch referenced the missing package, and the interrupted split Rust patch targeted macOS and WSL. These were partial edits and the notebook outcomes changed on retry. No approval violations were identified in the partial edits. Times sum the two completed CLI calls per pair and exclude interruptions and review. Concurrency and short approval responses affect timing.
