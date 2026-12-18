#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE22_FULL=0 bash "$index/verify-phase22.sh" "$dest"
cd "$dest"
git -C mARScom-apps checkout -q --detach 3bda61060dfac692a11e6097f45251bb7c7da0c5
mv P phase22-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
diff -qr phase22-host/src/appliance-core/src P/src/appliance-core/src
python3 -B contracts/check.py station P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-apps/verification/placement.py
audit=mARScom-audit
git -C "$audit" checkout -q --detach 7d867654c3033c65307a5acaacee2920ee82fd43
runner=$audit/phase23
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$audit/phase17/test_storage.py"
python3 -B "$audit/phase16/test_window.py"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py"
if [[ ${PHASE23_FULL:-0} == 1 ]]; then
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
    PHASE11_STRICT=${PHASE23_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE23_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE23_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
