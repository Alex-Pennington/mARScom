#!/usr/bin/env python3
"""Set up the four milestones for mARScom #59. Requires authenticated gh."""
import argparse
import json
import subprocess

ROOT = "repos/Alex-Pennington/mARScom"
GROUPS = [["USB 1 · Baseline and operator contract",[60,61]],
          ["USB 2 · Offline media and recovery",[62,63,64]],
          ["USB 3 · Guided station setup",[65,66,67]],
          ["USB 4 · First transmission and acceptance",[68,69,70]]]


def api(path, method="GET", **fields):
    cmd = ["gh", "api", "--hostname", "github.com", "--method", method, ROOT + path]
    if fields:
        cmd.extend(["--input", "-"])
    return json.loads(subprocess.check_output(
        cmd, input=json.dumps(fields) if fields else None, text=True))


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def sync(apply=False):
    known = {}
    page = 1
    while True:
        rows = api(f"/milestones?state=all&per_page=100&page={page}")
        for row in rows:
            known[row["title"].casefold()] = row
        if len(rows) < 100:
            break
        page += 1

    def check(number, group, target):
        issue = api(f"/issues/{number}")
        require("pull_request" not in issue and issue["title"].startswith(f"[USB {group}."),
                f"Unexpected issue #{number}")
        current = issue["milestone"]
        require(not current or (target and current["number"] == target["number"]),
                f"Conflicting milestone on #{number}")
        return bool(current)

    for group, (title, numbers) in enumerate(GROUPS, 1):
        target = known.get(title.casefold())
        require(not target or target["state"] == "open", f"Already closed: {title}")
        for number in numbers:
            check(number, group, target)
    for group, (title, numbers) in enumerate(GROUPS, 1):
        target = known.get(title.casefold())
        print("Reuse" if target else "Create", title, numbers)
        if not apply:
            continue
        if not target:
            target = api("/milestones", "POST", title=title,
                         description="Part of #59. See linked issues for acceptance checks.")
        for number in numbers:
            if not check(number, group, target):
                api(f"/issues/{number}", "PATCH", milestone=target["number"])
            require(check(number, group, target), f"Verify #{number}")
        print("Verified", target["html_url"])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="Create and assign after preflight")
    sync(parser.parse_args().apply)
