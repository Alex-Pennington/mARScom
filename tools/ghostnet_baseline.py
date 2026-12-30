#!/usr/bin/env python3
"""Compare local index files with the C10 snapshot in mARScom PR 124. No network."""
import argparse
import hashlib
import json
from pathlib import Path

# Measured from index 707c1f3e380c0bee7644570ba0eeef6ce66990b3.
EXPECTED = {
    "station-pins.txt": "d583fbd2bc67e3c002fe4e130c7345ca539f04823f73d0a82bdf96fb5ee3c826",
    "station-files.txt": "668ac181177a0b951916571c72eb0f875d8d9bfc8b990451f4eb12e70f694733",
    "station-candidate.json": "d202692724889f12b41edd9128b83c03f0eababe7af88d5c6f8f8665aadd403f",
}


def verify(folder):
    errors = []
    hashes = {}
    for name, wanted in EXPECTED.items():
        try:
            digest = hashlib.sha256((folder / name).read_bytes()).hexdigest()
        except OSError as exc:
            errors.append(str(exc))
            continue
        print(name, digest)
        hashes[name] = digest
        if digest != wanted:
            errors.append(f"{name} differs from C10")
    try:
        receipt = json.loads((folder / "station-candidate.json").read_bytes())
        if not isinstance(receipt, dict):
            raise ValueError("expected a JSON object")
        for name in ("station-pins.txt", "station-files.txt"):
            if not hashes.get(name) or receipt.get(name) != hashes[name]:
                errors.append(f"receipt mismatch for {name}")
        print("station", receipt.get("commit"), "core", receipt.get("core_commit"))
    except (OSError, ValueError) as exc:
        errors.append(f"invalid receipt: {exc}")
    for error in errors:
        print("HOLD", error)
    if not errors:
        print("MATCH: C10 files only. Check PR1 provenance, test results and approval separately.")
    return int(bool(errors))


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("index", type=Path, help="Directory containing the three index files")
    raise SystemExit(verify(parser.parse_args().index))
