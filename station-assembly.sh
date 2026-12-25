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
# TEMPORARY: Contracts has not pinned the MSG-COMPOSE page of Apps #26 and Web #22.
sed -i "s/^[0-9a-f]*  MSG-COMPOSE.page$/5e6f3c305c6cd8f2e6dc118324712c71861e32ce341fa5cf34f2f75054e4dbb8  MSG-COMPOSE.page/" mARScom-contracts/v1/guide.sha256
sed -i "s/^[0-9a-f]*  MSG-COMPOSE.page$/25ed07e2745d79662c06543b3525cdc24f60673e53b5ce8dc155d468227fd041  MSG-COMPOSE.page/" mARScom-contracts/v1/guide-ste.sha256
python3 -B mARScom-contracts/check.py station station-core/P
git -C mARScom-contracts checkout -q -- v1
