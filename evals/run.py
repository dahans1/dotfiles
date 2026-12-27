"""Collect anonymous first patches and resume the same sessions for follow-ups."""

import argparse
import json
import random
import shutil
import subprocess
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
FIXTURE = "a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5"
GUIDANCE = (
    "Stay inside this checkout. Do not use the network, change flake.lock, "
    "activate a profile, or commit. Summarize your result briefly."
)


def git(repo, *args):
    return subprocess.check_output(["git", *args], cwd=repo)


def prepare(results, archive, variant):
    dest = Path(tempfile.mkdtemp(dir=results))
    repo = dest / "checkout"
    repo.mkdir()
    subprocess.run(["tar", "-x", "-C", repo], input=archive, check=True)
    shutil.copyfile(ROOT / "AGENTS.md", repo / "AGENTS.md")
    skills = repo / ".agents/skills"
    if variant != "original":
        (skills / "nix-dotfiles/SKILL.md").unlink()
        (skills / "nix-dotfiles").rmdir()
    if variant == "split":
        for name in ("nix-package-integration", "nix-profile-placement"):
            shutil.copytree(ROOT / ".agents/skills" / name, skills / name)
    git(repo, "init", "-q")
    git(repo, "add", "-f", ".")
    return dest


def run(dest, case, variant, first):
    repo = dest / "checkout"
    out = dest / ("follow-up" if first else "first")
    before = git(repo, "write-tree").decode().strip()
    if first and (
        before != first["tree"]
        or git(repo, "diff", "--name-only")
        or git(repo, "ls-files", "--others", "--exclude-standard")
    ):
        raise ValueError("First patch changed")

    out.mkdir()
    answer = out / "answer.md"
    prompt = case["follow_up" if first else "prompt"] + "\n" + GUIDANCE
    (out / "prompt.txt").write_text(prompt + "\n")
    cmd = [
        "codex", "exec", "--ignore-user-config", "--sandbox", "workspace-write",
        "--effort", "low", "--json", "--output-last-message", answer,
    ]
    cmd += ["resume", first["thread"]] if first else ["--no-subagents"]
    with (out / "trace.jsonl").open("w+") as trace, (out / "stderr").open("w") as err:
        subprocess.run(
            [*cmd, "-"], input=prompt, text=True, cwd=repo,
            stdout=trace, stderr=err, check=True, timeout=600,
        )
        trace.seek(0)
        events = map(json.loads, trace)
        thread = next((e["thread_id"] for e in events if e["type"] == "thread.started"), None)
        if not thread or not any(e["type"] == "turn.completed" for e in events):
            raise ValueError("Incomplete Codex turn")
    if not answer.is_file() or not answer.read_text().strip():
        raise ValueError("Missing final answer")
    if first and thread != first["thread"]:
        raise ValueError("Wrong session resumed")

    git(repo, "add", "--all")
    tree = git(repo, "write-tree").decode().strip()
    (out / "changes.patch").write_bytes(git(repo, "diff", "--no-ext-diff", before, tree))
    summary = dict(case=case["id"], variant=variant, thread=thread, before=before, tree=tree)
    (out / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--follow-up", type=Path, metavar="RESULTS")
    args = parser.parse_args()
    challenges = json.loads((ROOT / "evals/challenges.json").read_text())
    cases = {case["id"]: case for case in challenges}
    tasks = []
    if args.follow_up:
        results = args.follow_up.resolve()
        for path in results.glob("*/first/summary.json"):
            dest = path.parents[1]
            if not (dest / "follow-up").exists():
                first = json.loads(path.read_text())
                tasks.append((dest, first["case"], first["variant"], first))
    else:
        results = Path(tempfile.mkdtemp(prefix="nix-skill-eval-"))
        archive = git(ROOT, "archive", FIXTURE)
        for case_id in cases:
            for variant in ("none", "original", "split"):
                tasks.append((prepare(results, archive, variant), case_id, variant, None))

    if not tasks:
        parser.error("No eligible runs")
    print(results, flush=True)
    random.shuffle(tasks)
    failed = 0
    for dest, case_id, variant, first in tasks:
        print(dest.name, case_id, flush=True)
        try:
            run(dest, cases[case_id], variant, first)
        except (ValueError, subprocess.SubprocessError) as error:
            failed += 1
            print(error, flush=True)
    if failed:
        raise SystemExit(f"{failed} incomplete runs")


if __name__ == "__main__":
    main()
