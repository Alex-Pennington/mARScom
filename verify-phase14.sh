#!/bin/bash
# Start from the verified historical release, then replace only child overlays.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE13_FULL=0 bash "$index/verify-phase13.sh" "$dest"
cd "$dest"
git -C mARScom-apps checkout -q --detach 46df89421c03d00e4f8dbac5054fd4b6bc66d091
git -C mARScom-network checkout -q --detach 4f8c4f759c2bbb6cc110f06a5353d3ed5d313586
git -C mARScom-station checkout -q --detach 39c24b9d26057a05f89b842faf6e33012693b133
audit=mARScom-audit
git -C "$audit" checkout -q --detach 99c07c76af85b9c8e57ab31f359c6f8d1111f798
mv P phase13-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
test -z "$(git -C pair/G remote)"
for name in tools/gale_rx.py tests/test_gale_rx.py docs/m8-dummy-load.md; do
    cp "mARScom-station/$name" "pair/G/$name"
    git -C pair/G add "$name"
done
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
(cd pair/G && python3 -IB tests/test_gale_rx.py Heard UnitAleGrant ArqRadio LiveRxLog BurstSeam)
python3 -B mARScom-network/verification/replay.py . "$audit" "$audit/phase14/evidence/replay"
python3 -B mARScom-network/verification/replay.py . "$audit" "$audit/phase14/evidence/idle"
python3 -B "$audit/phase14/verify.py"
if [[ ${PHASE14_FULL:-0} == 1 ]]; then
    cmake -S P/src/appliance-core -B ale-only -DCMAKE_BUILD_TYPE=Release -DPNA_ALE_ONLY=ON
    cmake --build ale-only -j "${JOBS:-2}"
    ctest --test-dir ale-only --output-on-failure
    (cd pair/G && python3 -IB tests/test_gale_key.py -k watchdog -k unkey)
    bash "$audit/phase10/live.sh"
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE14_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE14_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
