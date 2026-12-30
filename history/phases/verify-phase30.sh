#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE29_FULL=0 PHASE29_STRICT=0 bash "$index/verify-phase29.sh" "$dest"
cd "$dest"
git -C mARScom-network checkout -q --detach ab8b11eadebcefe56c3dd29ea51cd74a4fd64d19
git -C mARScom-apps checkout -q --detach f1a966e0e4d0afddc0fb7ed578de4f58dde26952
mv P phase29-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -B contracts/check.py station P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-apps/verification/placement.py
audit=mARScom-audit
git -C "$audit" checkout -q --detach 3d6efe6179d4d9b52dd5d6d3fa077c7b74b45bbf
runner=$audit/phase30
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py"
if [[ ${PHASE30_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network30 -DCMAKE_BUILD_TYPE=Release
    cmake --build network30 -j "${JOBS:-2}"
    ctest --test-dir network30 --output-on-failure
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
    python3 -B "$audit/phase26/test_admission.py" .
    python3 -B "$audit/phase9/queue_test.py" .
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE30_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE30_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE30_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
