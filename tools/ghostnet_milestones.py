#!/usr/bin/env python3
"""Create missing milestones and attach only the 12 preview issues in mARScom."""
import argparse
import json
from pathlib import Path
import subprocess

REPO = "repos/Alex-Pennington/mARScom"
CONFIG = Path(__file__).resolve().parents[1] / "docs/ghostnet-preview/milestones.json"


def api(path, method="GET", **fields):
    cmd = ["gh", "api", "--hostname", "github.com", "--method", method, REPO + path]
    if fields:
        cmd += ["--input", "-"]
    return json.loads(subprocess.check_output(
        cmd, input=json.dumps(fields) if fields else None, text=True))


def require(value, message):
    if not value:
        raise SystemExit(message)


def check(request, number, title, milestone):
    issue = request(f"/issues/{number}")
    require("pull_request" not in issue and issue["title"] == title,
            f"Unexpected issue title or type at #{number}. Review the manifest.")
    current = issue["milestone"]
    if current is None:
        return False
    require(milestone and current["number"] == milestone["number"],
            f"Conflicting assignment at #{number}. No reassignment allowed.")
    return True


def sync(apply=False, request=api):
    groups = json.loads(CONFIG.read_text(encoding="utf-8"))
    numbers = [int(n) for group in groups for n in group["issues"]]
    require(sorted(numbers) == list(range(130, 142)), "Unexpected task list")
    require(len(groups) == len({g["title"].casefold() for g in groups}) == 4,
            "Expected four distinct milestones")
    known = {}
    page = 1
    while True:
        rows = request(f"/milestones?state=all&per_page=100&page={page}")
        for row in rows:
            known[row["title"].casefold()] = row
        if len(rows) < 100:
            break
        page += 1
    for group in groups:
        target = known.get(group["title"].casefold())
        require(not target or target["state"] == "open",
                f"Milestone closed: {group['title']}")
        if target:
            require(target["title"] == group["title"] and
                    target["description"] == group["description"],
                    f"Existing milestone differs: {group['title']}. Review first.")
        pending = [n for n, title in group["issues"].items()
                   if not check(request, n, title, target)]
        print("Reuse" if target else "Create", group["title"], "pending", pending)
    if not apply:
        print("Preview only. No changes made.")
        return
    for group in groups:
        target = known.get(group["title"].casefold())
        if target is None:
            target = request("/milestones", "POST", title=group["title"],
                             description=group["description"])
        for n, title in group["issues"].items():
            if not check(request, n, title, target):
                request(f"/issues/{n}", "PATCH", milestone=target["number"])
            require(check(request, n, title, target), f"Assignment not verified: #{n}")
        print("Verified", target["html_url"])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="Write after preflight")
    try:
        sync(parser.parse_args().apply)
    except (OSError, subprocess.CalledProcessError, json.JSONDecodeError) as exc:
        raise SystemExit(f"GitHub CLI unavailable or returned an error. Check the last verified group before retrying. {exc}") from None
