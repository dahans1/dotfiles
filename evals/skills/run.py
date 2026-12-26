"""Compare implicit Codex skill selection and collect candidate patches for review."""

import argparse
import json
import random
import shutil
import subprocess
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
# Last revision before the GitHub CLI, Linux module and Ghostty changes.
FIXTURE = "384bb7f62b4435e400ec2138e7b77ac17a462642"
CASES = json.loads((HERE / "cases.json").read_text())
VARIANTS = ("none", "original", "split")
GUIDANCE = (
    "Stay inside this checkout. Do not use the network, change flake.lock, "
    "activate a profile, or commit. Summarize your result briefly."
)


def run(case, variant, results, archive, descriptions):
    # The agent sees its working directory. Keep both task and variant out of it.
    dest = Path(tempfile.mkdtemp(dir=results))
    repo = dest / "checkout"
    repo.mkdir(parents=True)
    subprocess.run(["tar", "-x", "-C", repo], input=archive, check=True)

    def git(*args):
        return subprocess.check_output(["git", *args], cwd=repo)

    skills = repo / ".agents/skills"
    if variant != "original":
        (skills / "nix-dotfiles/SKILL.md").unlink()
        (skills / "nix-dotfiles").rmdir()
    if variant == "split":
        for name in ("nix-package-integration", "nix-profile-placement"):
            shutil.copytree(ROOT / ".agents/skills" / name, skills / name)
    available = {p.parent.name: p.read_text().strip() for p in skills.glob("*/SKILL.md")}
    git("init", "-q")
    git("add", "-f", ".")
    before = git("write-tree").strip()
    cmd = [
        "codex", "exec", "--ephemeral", "--ignore-user-config", "--no-subagents",
        "--sandbox", "workspace-write", "--effort", "low", "--json",
    ]
    if descriptions:
        cmd.extend(["--disable", "omit_skill_descriptions"])

    prompt = case["prompt"] + "\n" + GUIDANCE
    start = time.monotonic()
    with (dest / "trace.jsonl").open("w") as log, (dest / "stderr").open("w") as err:
        result = subprocess.run(
            [*cmd, "-"], input=prompt, text=True,
            cwd=repo, stdout=log, stderr=err, timeout=420,
        )
    seconds = round(time.monotonic() - start, 1)
    events = [json.loads(line) for line in (dest / "trace.jsonl").read_text().splitlines()]
    items = [e["item"] for e in events if e["type"] == "item.completed"]
    messages = [i["text"] for i in items if i["type"] == "agent_message"]
    usage = [e["usage"] for e in events if e["type"] == "turn.completed"]
    if result.returncode or not messages or not usage:
        raise RuntimeError(f"Failed run in {dest}, inspect trace.jsonl and stderr")
    # Count complete skill reads, including wildcard reads. Review partial reads in the trace.
    reads = [
        i["aggregated_output"] for i in items
        if i["type"] == "command_execution" and i.get("exit_code") == 0
    ]
    loaded = sorted(name for name, body in available.items() if any(body in s for s in reads))
    git("add", "--intent-to-add", "--", ".")
    (dest / "changes.patch").write_bytes(git("diff", "--no-ext-diff", before))
    (dest / "answer.md").write_text(messages[-1])
    (dest / "prompt.txt").write_text(prompt + "\n")
    summary = dict(
        case=case["id"], variant=variant, reads=loaded, seconds=seconds, usage=usage[-1],
    )
    (dest / "summary.json").write_text(json.dumps(summary, indent=2) + "\n")
    print(dest.name, case["id"], flush=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--case", choices=[case["id"] for case in CASES])
    parser.add_argument("--variant", choices=VARIANTS)
    parser.add_argument("--descriptions", action="store_true", help="Show skill descriptions to Codex")
    args = parser.parse_args()
    cases = [case for case in CASES if args.case in (None, case["id"])]
    variants = [args.variant] if args.variant else list(VARIANTS)
    archive = subprocess.check_output(["git", "archive", FIXTURE], cwd=ROOT)
    results = Path(tempfile.mkdtemp(prefix="nix-skill-eval-"))
    print(results, flush=True)
    with ThreadPoolExecutor(max_workers=3) as pool:
        for case in cases:
            random.shuffle(variants)
            runs = [
                pool.submit(run, case, variant, results, archive, args.descriptions)
                for variant in variants
            ]
            for future in runs:
                future.result()
