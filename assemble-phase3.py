"""Install the two child trees in a disposable, verified Phase 2 build."""
from pathlib import Path
import json
import shutil
import subprocess
import sys


def require(ok, message):
    if not ok:
        raise SystemExit(message)


def git(root, *args):
    return subprocess.check_output(["git", "-C", root, *args], text=True).strip()


def assemble(base):
    g = base / "pair/G"
    p = base / "pair/P"
    contracts = base / "mARScom-contracts"
    require(not git(g, "remote") and not git(p, "remote"), "Use a remote-free Phase 2 pair")
    for tree, expected in [(g, "c72577b56147de00cdaa429c29990763918d7c92"),
                           (p, "15e7a2a38473d3587dd30d782e9dcd9aaf82bc53")]:
        require(git(tree, "write-tree") == expected and not git(tree, "diff", "--name-only")
                and not git(tree, "ls-files", "--others", "--exclude-standard"),
                f"Expected a fresh Phase 2 assembly at {tree}")

    owners = json.loads((contracts / "v1/G.layers.json").read_text())["modules"]
    inputs = {}
    for child, groups in [("modem", {"DSP", "APPA"}), ("link", {"ALEPHY", "LINK", "3G", "ARQ", "SIM"})]:
        root = base / ("mARScom-" + child)
        files = set(git(root, "ls-files", "--", "src", "tests", "tools", "third_party").splitlines())
        required = {"src/" + name for name, module in owners.items() if module in groups}
        required.update({"tools/sis.py", "tools/arq_ctl.py", "tools/lqa_db.py"} if child == "link"
                        else {"tools/appa_tx.py", "tools/live_110a.py", "tools/live_110d.py"})
        require(required <= files, f"{child} lacks {sorted(required - files)}")
        require(not files.intersection(inputs), "Duplicate child ownership")
        for name in files:
            source = root / name
            require(source.is_file() and not source.is_symlink(), f"Invalid source {name}")
            require(source.resolve().is_relative_to(root.resolve()), f"External file {name}")
            require((g / name).resolve().is_relative_to(g.resolve()), f"Invalid destination {name}")
            if name not in ("tools/live_110d.py", "tools/modem_payload.py", "tests/test_payload.py"):
                require((g / name).read_bytes() == source.read_bytes(), f"Unreviewed extraction delta {name}")
            inputs[name] = source

    for name, source in inputs.items():
        shutil.copy2(source, g / name)
    subprocess.run([sys.executable, "-B", contracts / "check.py", g, p], check=True)
    print(f"Installed and checked {len(inputs)} child files")


if __name__ == "__main__":
    assemble(Path(sys.argv[1]).resolve())
