"""Collect anonymous first patches and optional follow-ups from local Codex sessions."""

import argparse
import json
import random
import shutil
import subprocess
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
FIXTURES = {
    "cases": "384bb7f62b4435e400ec2138e7b77ac17a462642",
    "challenges": "a85e074a4ad2dd3b9eaaf2898cd2d3eba084b8b5",
}
VARIANTS = ("none", "original", "split")
GUIDANCE = (
    "Stay inside this checkout. Do not use the network, change flake.lock, "
    "activate a profile, or commit. Summarize your result briefly."
)


def git(repo, *args):
    return subprocess.check_output(["git", *args], cwd=repo)


def prepare(results, archive, variant):
    # Both the task and the setup would otherwise leak through the working directory.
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


def run(dest, case, variant, descriptions, previous=None):
    repo = dest / "checkout"
    out = dest / ("follow-up" if previous else "first")
    before = git(repo, "write-tree").decode().strip()
    if previous and (
        before != previous["tree"]
        or git(repo, "diff", "--name-only")
        or git(repo, "ls-files", "--others", "--exclude-standard")
    ):
        raise ValueError(f"First patch changed in {dest}")
    out.mkdir()
    available = {
        p.parent.name: p.read_text().strip() for p in repo.glob(".agents/skills/*/SKILL.md")
    }
    cmd = [
        "codex", "exec", "--ignore-user-config", "--sandbox", "workspace-write",
        "--effort", "low", "--json",
    ]
    if descriptions:
        cmd.extend(["--disable", "omit_skill_descriptions"])
    if previous:
        cmd.extend(["resume", previous["thread"]])
    else:
        cmd.append("--no-subagents")
        if "follow_up" not in case:
            cmd.append("--ephemeral")
    prompt = case["follow_up" if previous else "prompt"] + "\n" + GUIDANCE
    (out / "prompt.txt").write_text(prompt + "\n")
    start = time.monotonic()
    with (out / "trace.jsonl").open("w") as log, (out / "stderr").open("w") as err:
        result = subprocess.run(
            [*cmd, "-"], input=prompt, text=True,
            cwd=repo, stdout=log, stderr=err, timeout=600,
        )
    seconds = round(time.monotonic() - start, 1)
    events = [json.loads(line) for line in (out / "trace.jsonl").read_text().splitlines()]
    items = [e["item"] for e in events if e["type"] == "item.completed"]
    messages = [i["text"] for i in items if i["type"] == "agent_message"]
    usage = [e["usage"] for e in events if e["type"] == "turn.completed"]
    threads = [e["thread_id"] for e in events if e["type"] == "thread.started"]
    if result.returncode or not messages or not usage or not threads:
        raise RuntimeError(f"Failed run in {out}, inspect trace.jsonl and stderr")
    if previous and threads[-1] != previous["thread"]:
        raise RuntimeError(f"Wrong thread in {out}")
    reads = [
        i["aggregated_output"] for i in items
        if i["type"] == "command_execution" and i.get("exit_code") == 0
    ]
    loaded = sorted(name for name, body in available.items() if any(body in s for s in reads))
    git(repo, "add", "--all")
    tree = git(repo, "write-tree").decode().strip()
    (out / "changes.patch").write_bytes(git(repo, "diff", "--no-ext-diff", before, tree))
    (out / "answer.md").write_text(messages[-1])
    summary = dict(
        case=case["id"], variant=variant, reads=loaded, seconds=seconds, usage=usage[-1],
        thread=threads[-1], before=before, tree=tree, descriptions=descriptions,
    )
    (out / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(dest.name, case["id"], flush=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--suite", choices=FIXTURES, default="cases")
    parser.add_argument("--case")
    parser.add_argument("--variant", choices=VARIANTS)
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("--descriptions", action="store_true", help="Show skill descriptions")
    parser.add_argument("--follow-up", type=Path, metavar="RESULTS")
    args = parser.parse_args()
    suite = "challenges" if args.follow_up else args.suite
    cases = json.loads((HERE / f"{suite}.json").read_text())
    chosen = {c["id"]: c for c in cases if args.case in (None, c["id"])}
    if not chosen:
        parser.error("Unknown case for this suite")
    tasks = []
    if args.follow_up:
        results = args.follow_up.resolve()
        for path in results.glob("*/first/summary.json"):
            dest = path.parents[1]
            first = json.loads(path.read_text())
            variant = first["variant"]
            if first["case"] not in chosen or args.variant not in (None, variant):
                continue
            if not (dest / "follow-up").exists():
                tasks.append((dest, chosen[first["case"]], variant, first["descriptions"], first))
    else:
        results = Path(tempfile.mkdtemp(prefix="nix-skill-eval-"))
        archive = git(ROOT, "archive", FIXTURES[suite])
        for case in chosen.values():
            for variant in VARIANTS:
                if args.variant in (None, variant):
                    tasks.append((prepare(results, archive, variant), case, variant, args.descriptions))
    print(results, flush=True)
    if not tasks:
        parser.error("No eligible runs")
    random.shuffle(tasks)
    failed = 0
    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        futures = [pool.submit(run, *task) for task in tasks]
        for future in as_completed(futures):
            try:
                future.result()
            except (RuntimeError, subprocess.SubprocessError, ValueError) as error:
                failed += 1
                print(error, flush=True)
    if failed:
        raise SystemExit(f"{failed} incomplete runs")


if __name__ == "__main__":
    main()
