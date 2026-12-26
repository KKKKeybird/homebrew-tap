"""Select Homebrew checks from a PR's merged tree, or all packages on dispatch."""

import json
import os
from pathlib import Path, PurePosixPath
import re
import subprocess


def paths(*args):
    data = subprocess.check_output(["git", *args])
    return {os.fsdecode(name) for name in data.split(b"\0") if name}


def plan(tracked, changed=None):
    full = changed is None
    selected = set(tracked if full else changed)
    if "lib/fn_signed_download_strategy.rb" in selected:
        selected.add("Casks/fn-sync.rb")

    packages = {}
    for path in sorted(selected & tracked):
        file = PurePosixPath(path)
        kind = {"Casks": "cask", "Formula": "formula"}.get(file.parts[0])
        if not kind or file.suffix != ".rb":
            continue
        token = file.stem
        if not re.fullmatch(r"[a-z0-9][a-z0-9+_.@-]*", token):
            raise ValueError(f"Unexpected package name: {token!r}")
        # Reuse one runner for both AstrCopy builds only if both were selected.
        name = "astrcopy" if path == "Formula/astrcopy-source.rb" else token
        job = packages.setdefault(name, {"cask": "", "formula": ""})
        if job[kind]:
            raise ValueError(f"Duplicate {kind} for {name}")
        job[kind] = token

    sync = full or ".github/scripts/sync-casks.sh" in selected
    return {
        "packages": list(packages.values()),
        "sync": sync,
        "astrcopy": sync or "astrcopy" in packages or bool(selected & {
            ".github/scripts/sync-astrcopy.rb", ".github/workflows/sync-astrcopy.yml",
            "tests/test_astrcopy_sync.rb",
        }),
        "finetune": full or "finetune-nightly" in packages or bool(selected & {
            ".github/finetune-nightly.json", ".github/scripts/sync-finetune-nightly.py",
            ".github/workflows/sync-finetune-nightly.yml", "tests/test_finetune_nightly_sync.py",
        }),
    }


def select(event, base):
    tracked = paths("ls-files", "-z", "--", "Casks", "Formula")
    if event == "workflow_dispatch":
        return plan(tracked)
    if event != "pull_request" or not re.fullmatch(r"[0-9a-f]{40}", base):
        raise ValueError("Expected a PR base commit or a manual run")
    # Compare the base to the tested merge. Intersect with the current tree
    # so deletes vanish and renames check the destination, even across folders.
    changed = paths("diff", "--name-only", "--no-renames", "-z", base, "HEAD", "--")
    for path in changed.copy():
        if path.startswith("audit_exceptions/") and path.endswith(".json"):
            # Exemptions are keyed by token. Include removed exemptions too.
            before = subprocess.run(["git", "show", f"{base}:{path}"], capture_output=True)
            old = json.loads(before.stdout) if before.returncode == 0 else {}
            file = Path(path)
            new = json.loads(file.read_bytes()) if file.is_file() else {}
            for token in old.keys() | new.keys():
                if token not in old or token not in new or old[token] != new[token]:
                    changed.add(f"Casks/{token}.rb")
    return plan(tracked, changed)


if __name__ == "__main__":
    for key, value in select(os.environ["GITHUB_EVENT_NAME"], os.getenv("BASE_SHA", "")).items():
        print(f"{key}={json.dumps(value, separators=(',', ':'))}")
