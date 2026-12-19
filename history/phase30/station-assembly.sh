#!/bin/bash
# Enter a fresh verified Phase 21 workspace before running this script.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
while read -r repo sha; do
    test -z "$(git -C "$repo" remote)"
    git -C "$repo" checkout -q --detach "$sha"
done < "$index/station-pins.txt"
python3 -B mARScom-apps/assemble.py mARScom-network contracts station-core/P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -B "$index/station-tree.py" . greybeard-ale-public station
python3 -IB station/tools/harness.py check-path-map
python3 -IB station/tools/harness.py plan t0 t1 choice6 --stations
python3 -B contracts/check.py station station-core/P
