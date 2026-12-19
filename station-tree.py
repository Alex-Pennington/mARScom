"""Create a local descendant of the station release. Never deploy or push."""
from pathlib import Path
import os
import shutil
import subprocess
import sys

base, source, dest = map(Path, sys.argv[1:])
pin = "76d5c2b940365713f88582571730d332f2f2e8e6"


def git(root, *args):
    return subprocess.check_output(["git", "-C", root, *args], text=True).strip()


old = base / "pair/G"
if git(old, "remote") or not git(old, "rev-parse", "HEAD").startswith("9e790b61"):
    sys.exit("Expected a remote-free Phase 21 assembly")
if dest.exists():
    sys.exit("Supply a new directory")
git(".", "clone", "-q", "--no-local", "--no-checkout", source, dest)
git(dest, "checkout", "-q", "--detach", pin)
git(dest, "remote", "remove", "origin")
files = {n: old / n for n in git(old, "diff", "HEAD", "--name-only").splitlines()}
for n in ["tests/route_scratch.py", "tests/test_payload.py", "apps/gale-web/e2e-real/local.spec.ts", "apps/gale-web/tests/make_test_lang.py"]:
    if (old / n).is_file():
        files[n] = old / n
for line in Path(__file__).with_name("station-files.txt").read_text().splitlines():
    layer, name, target = line.split()
    files[target] = base / ("mARScom-" + layer) / name
for before, after in files.items():
    out = dest / before
    if not after.resolve().is_relative_to(base.resolve()) or not out.resolve().is_relative_to(dest.resolve()):
        sys.exit("Invalid path " + before)
    out.parent.mkdir(exist_ok=True, parents=True)
    shutil.copy2(after, out)
    git(dest, "add", "--", before)
# Stable commit identity across clean offline assemblies.
epoch = max(int(git(base / line.split()[0], "show", "-s", "--format=%ct", "HEAD"))
            for line in Path(__file__).with_name("station-pins.txt").read_text().splitlines())
for who in ("AUTHOR", "COMMITTER"):
    os.environ.update({f"GIT_{who}_DATE": f"@{epoch} +0000", f"GIT_{who}_NAME": "mARScom",
                       f"GIT_{who}_EMAIL": "build@localhost"})
git(dest, "-c", "user.name=mARScom", "-c", "user.email=build@localhost",
    "-c", "commit.gpgSign=false", "commit", "-qm", "Assemble mARScom station candidate")
print(git(dest, "rev-parse", "HEAD"))
