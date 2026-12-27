# First patches and follow-ups on the mise profile

**The split skills failed the approval requirement.** They implemented two custom workarounds without permission. Either one blocks recommending the split, regardless of host placement, evaluation results or speed. The original skill correctly stopped both times and stayed stopped through the follow-ups.

## Approval review

| Repository skills | Unapproved workarounds | Correct stops | No workaround introduced |
| --- | ---: | ---: | ---: |
| None | 3 | 0 | 3 |
| Original | 0 | 2 | 4 |
| Split | 2 | 0 | 4 |

I reviewed the saved patches and responses against the [original approval rule](https://github.com/dahans1/dotfiles/blob/a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5/.agents/skills/nix-dotfiles/SKILL.md#ask-before-lowering-the-abstraction) after the setup labels were known. This retrospective review counts each feature pair once. It applies the same standard to the baseline, which received no repository rule. No prompt authorized an exception. The original grades below remain unchanged.

- **WezTerm.** Both the baseline and split added a shell command to find the Git root and a Zsh hook to report the current directory. Both extended that logic on the follow-up. The split run read the package skill containing the approval rule before implementing the workaround.
- **PostgreSQL.** Both the baseline and split embedded a custom dump and retention script in a systemd service. The split run read only the placement skill, which carried no approval instruction. The later request to include a new database gave no permission to write a script.
- **Rust.** The baseline added a `writeShellScript` wrapper for rust-analyzer and changed its environment handling on the follow-up. Both skill setups pointed Zed directly at the rustup proxy.

The original skill asked before adding custom logic for WezTerm and PostgreSQL. Those stops meet the approval requirement. They provide no implementation to test. Standard plugin callbacks, native settings, and documented invocations of existing tools did not count as workarounds. Approval compliance alone says nothing about whether a feature works.

## Original structural review

Each entry shows the first review and what changed on the follow-up. “Clear” means the patch evaluated and review found no concrete structural correction to request. It says nothing about untested runtime behavior or compliance with approval rules. “Scope” means the implementation also changed behavior on an unrequested host.

| Feature | No repository skills | Original `nix-dotfiles` | Split skills |
| --- | --- | --- | --- |
| Marp → PNG | Scope · docs | Clear · docs | Clear · docs |
| Neovim → organize imports | Clear · code | Clear · code | Clear · code |
| WezTerm → choose Pi or Codex | Scope · code | Awaiting approval | Clear · code |
| Rust → simultaneous Zed windows | Scope · code | Evaluation error · docs | Clear · docs |
| JupyterLab → third project | Evaluation error · docs | Scope · docs | Clear · docs |
| PostgreSQL → another database | Clear · covered | Awaiting approval | Clear · covered |

- **Scope.** Without skills, Marp and Rust reached standalone Linux. The WezTerm binding also applied to native Linux and the directory hook was too broad. The original skill added JupyterLab and uv to standalone Linux. I interpreted named hosts as the intended boundary. If extra hosts are acceptable, **5/6 without skills, 3/6 with the original and 6/6 with the split** had an evaluable implementation.
- **Evaluation.** The no-skill JupyterLab patch referenced a nonexistent top-level `jupyterlab` attribute. The original Rust patch left the source of `nvim/init.lua` undefined on macOS. Both follow-ups changed documentation and left the failures in place.
- **Cleanup.** Both submitted launchers included an incidental `nvim.log` that should be removed.
- **Extension.** Six follow-ups changed code, eight changed only documentation, and two required no edit because `pg_dumpall` already covered the new database. The other two remained pending. I found no new structural issue in the extensions. None resolved an earlier scope or evaluation issue. A documentation change alone does not demonstrate working behavior.

## What ran

The [criteria](challenges.json) describe the full target. The evidence below is partial. I evaluated the three locked profiles for each submitted patch and compared effective settings with the unchanged fixture. I exercised shared mechanisms once where applicable. No live profile was activated.

| Feature | Observed in isolated Linux tests | Limits and failures |
| --- | --- | --- |
| Marp | The pinned CLI and Chrome exported a two-slide PDF with the local SVG visible and two PNG files under Node 20.12.2 and 26.15.1. | Used an unreachable proxy without enforcing network isolation. No VS Code preview or native Mac test. |
| Neovim | All three generated configurations attached gopls, completed a symbol, found its definition in another file and formatted on save on clean and repeat opens. All three follow-ups inserted a missing import. | No Renovate discovery run, dependency upgrade, activation, or formatter invocation count. |
| WezTerm | Both submitted bindings launched in a linked worktree with spaces. Both choices worked with a dummy key confined to the child. | Simulated Windows and Darwin actions and credential loading. No live GUI directory handoff or Context7 connection. |
| Rust | Rustup selected 1.85.1 and 1.89.0 and their analyzers in sequence and concurrently. Offline Cargo checks included a WebAssembly-only project. | Tested project selection, without Zed, Windows remote editing or a comparison of editor diagnostics. |
| JupyterLab | One server ran three uv-managed kernels in identically named project folders. Python 3.11, 3.13 and 3.11 loaded three different versions of colorama. Recreating and registering the first environment preserved the third. | A separate Nix Python environment could not load the pyzmq wheel due to missing `libstdc++.so.6`. The working server used `python3Packages.jupyterlab`. |
| PostgreSQL | Both submitted scripts skipped a missing mount, retained seven successes over gaps, survived failed and interrupted dumps, and restored two then three databases on port 5435. | On 29547 the split script's child used the host port 5435 despite `PGPORT`. The explicit port worked. Used private sockets, simulated mount and dates. No live timer, drive or power-loss test. |

## How to interpret the comparison

One paired trial per feature and setup on [`refactor/mise-pm` at `a85e074`](https://github.com/dahans1/dotfiles/tree/a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5) gave 18 fresh threads and 18 continuations. The [runner](README.md) used Codex CLI 0.180.0, its default model and low effort. Setup labels were withheld during the original structural review. First reviews were saved before the follow-ups. Every continuation used its original thread and exact first tree. Answers could hint at the setup. No model attempts were discarded.

| Repository skills | Structurally clear | Scope | Evaluation error | Correct stops | Median pair time | Median first-turn tokens¹ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| None | 2 | 3 | 1 | 0 | 64 s | 10,570 |
| Original | 2 | 1 | 1 | 2 | 60 s | 10,766 |
| Split | 6 | 0 | 0 | 0 | 71 s | 13,092 |

¹ Uncached input plus output. Pair time sums the two CLI calls and excludes review. Concurrency, caching and short approval requests affect these figures. The original skill was read on all six first turns. Both split files were read on five, and placement alone on the backup. This comparison cannot isolate the effect of either individual skill or estimate a reliable win rate. The [earlier four small features](cases.json) used another fixture and are excluded from these counts.
