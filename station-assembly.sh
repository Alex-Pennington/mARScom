#!/bin/bash
# Run in a fresh suite workspace with the two local, read-only fallback checkouts.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
while read -r repo sha; do
    test -z "$(git -C "$repo" remote)"
    git -C "$repo" checkout -q --detach "$sha"
done < "$index/station-pins.txt"
python3 -B "$index/station-tree.py" .
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -IB station/tools/harness.py check-path-map
python3 -IB station/tools/harness.py plan t0 t1 choice6 --stations
python3 -B mARScom-contracts/check.py station station-core/P
