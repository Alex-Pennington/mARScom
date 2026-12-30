#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE23_FULL=0 bash "$index/verify-phase23.sh" "$dest"
cd "$dest"
git -C mARScom-network checkout -q --detach c97c77b852e11cfbb39d82a75c47ac50abf065af
git -C mARScom-apps checkout -q --detach 1369ff22d60240e71734a3c610c48497d7dcfe98
mv P phase23-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -B contracts/check.py station P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-apps/verification/placement.py
audit=mARScom-audit
git -C "$audit" checkout -q --detach 17037595a6afdf7caf2a55b006622a150d420295
runner=$audit/phase24
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$audit/phase17/test_storage.py"
python3 -B "$audit/phase16/test_window.py"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py"
if [[ ${PHASE24_FULL:-0} == 1 ]]; then
    cmake -S mARScom-network -B network24 -DCMAKE_BUILD_TYPE=Release
    cmake --build network24 -j "${JOBS:-2}"
    ctest --test-dir network24 --output-on-failure
    cmake -S P/src/appliance-core -B ale-only -DCMAKE_BUILD_TYPE=Release -DPNA_ALE_ONLY=ON
    cmake --build ale-only -j "${JOBS:-2}"
    ctest --test-dir ale-only --output-on-failure
    (cd pair/G && python3 -IB tests/test_gale_key.py -k watchdog -k unkey)
    bash "$audit/phase10/live.sh"
    python3 -B mARScom-apps/verification/workers.py .
    python3 -B mARScom-apps/verification/status.py .
    bP/appliance-core --check-services mARScom-station/plans/services --services-unlocked
    python3 -B "$audit/phase21/test_views.py" .
    python3 -B "$audit/phase19/test_dispatch.py" .
    python3 -B "$audit/phase9/queue_test.py" .
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE24_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE24_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE24_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
