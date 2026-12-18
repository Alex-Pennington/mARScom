"""Check Phase 0 metadata against the two pinned, clean checkouts. No builds."""
import ast
import csv
import json
import subprocess
import sys
from collections import Counter
from pathlib import Path
from urllib.parse import unquote

if len(sys.argv) != 3 or not __debug__:
    sys.exit("Run python3 verify.py GREYBEARD PHOENIX without -O")
root = Path(__file__).resolve().parent
G, P = map(Path, sys.argv[1:])
C = P / "src/appliance-core"
W = G / "apps/gale-web/src/core"
pins = {"G": (G, "greybeard-ale-public", "9e790b613d5d88330b50681082e6b70f83ca57d8"),
        "P": (P, "phoenix_nest_mars", "f1e2d4024907cf46389875acc77d6846b5e70cc2")}


def git(directory, *args):
    return subprocess.check_output(["git", "-C", directory, *args], text=True).strip()


def load(path):
    return json.loads(path.read_text())


data = {}
for f in sorted((root / "inventory").glob("*.csv")):
    with f.open(newline="") as stream:
        rows = list(csv.DictReader(stream))
    assert rows and all(None not in row and None not in row.values() for row in rows), f
    data[f.stem] = rows

groups = {row["Group"]: row["Layer"] for row in data["groups"]}
paths = set()
urls = set()
for key, (repo, name, rev) in pins.items():
    assert git(repo, "rev-parse", "HEAD") == rev and not git(repo, "status", "--porcelain"), name
    for path in git(repo, "ls-files").splitlines():
        paths.add((key, path))
        urls.add(f"https://github.com/Alex-Pennington/{name}/blob/{rev}/{path}")
assert len(paths) == len(data["files"]) == 3363
assert paths == {(row["Repo"], row["Path"]) for row in data["files"]}
for table, rows in data.items():
    for row in rows:
        if "Group" in row:
            assert groups[row["Group"]] == row["Layer"], (table, row)
        for text in row.values():
            if text.startswith("https://github.com/"):
                assert unquote(text.split("#")[0]) in urls, (table, text)
test_files = {(r["Repo"], r["Path"]) for r in data["test-files"]}
assert test_files == {(r["Repo"], r["Path"]) for r in data["files"] if r["Role"] == "suite or support"}
assert all((r["Repo"], r["Path"]) in test_files for r in data["cases"])
assert sum(int(r["Case markers"]) for r in data["test-files"]) == len(data["cases"])
assert all(("G", str(p.relative_to(G))) in test_files for p in (G / "tests").glob("test_*.py"))
assert all(("P", str(p.relative_to(P))) in test_files for p in (C / "tests").glob("test_*.cpp"))
for pattern in ("*.spec.ts", "*.test.ts", "*.test.tsx", "*.test.mjs"):
    assert all(("G", str(p.relative_to(G))) in test_files for p in (G / "apps/gale-web").rglob(pattern)
               if "node_modules" not in p.parts)
modes = [json.loads(line) for line in (G / "docs/mode-table.jsonl").read_text().splitlines()]
assert len(modes) == len(data["modes"]) == len({(m["mode"], m["direction"]) for m in modes}) == 256
for m, r in zip(modes, data["modes"]):
    assert (r["Mode"], r["Direction"], r["Stored result"], r["WIP result"]) == (
        m["mode"], m["direction"], m["result"], (m.get("wip") or {}).get("result", ""))
baseline = load(G / "tests/baseline.json")["rows"]
assert set(baseline) == {r["Historical row"] for r in data["baseline"]}
api = load(C / "api/core-api.json")["commands"]
web = load(W / "core-api.json")["commands"]
assert api.keys() == web.keys() == {r["Command"] for r in data["api"]}
assert [k for k in api if api[k] != web[k]] == ["status"]
assert sum("reply" in v for v in api.values()) == 21
pages = [{f.name: f.read_bytes() for f in d.glob("*.page")} for d in (C / "guide", W / "core-guide")]
a, b = pages
assert {r["Page"]: r["Check"] for r in data["guide-parity"]} == {
    n: "web only" if n not in a else "core only" if n not in b else "identical" if a[n] == b[n] else "differs"
    for n in a.keys() | b.keys()}
manifest = load(G / "tools/harness_targets.json")
ids = [t["id"] for t in manifest["targets"]] + list(manifest["components"]) + list(manifest["systems"])
assert Counter(ids) == Counter(t["Name"] for t in data["harness"])
assert Counter(t["Build"] for t in data["ctest"]) == dict(G=13, P=72, M=65, C=2, V=148)
tree = ast.parse((G / "tools/m110_modem.py").read_text())
unit = ast.literal_eval(next(x.value for x in tree.body if isinstance(x, ast.Assign) and x.targets[0].id == "GROUPS"))
assert {n: k for k, (_, names) in unit.items() for n in names} == {
    t["Registration"]: t["M110 unit group"] for t in data["ctest"]
    if t["Build"] == "M" and t["M110 unit group"] in unit}
print(f"Verified {len(data)} tables, {len(paths)} paths and the recorded compatibility differences.")
