#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE18_FULL=0 bash "$index/verify-phase18.sh" "$dest"
cd "$dest"
bash "$index/dispatch-assembly.sh"
audit=mARScom-audit
git -C "$audit" checkout -q --detach f16943fd9ac9f2bd5c0fde997810fb22ffde113b
runner=$audit/phase19
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$audit/phase17/test_storage.py"
python3 -B "$audit/phase16/test_window.py"
python3 -B "$runner/test_compare.py"
python3 -B "$runner/verify.py"
if [[ ${PHASE19_FULL:-0} == 1 ]]; then
    cmake -S P/src/appliance-core -B ale-only -DCMAKE_BUILD_TYPE=Release -DPNA_ALE_ONLY=ON
    cmake --build ale-only -j "${JOBS:-2}"
    ctest --test-dir ale-only --output-on-failure
    (cd pair/G && python3 -IB tests/test_gale_key.py -k watchdog -k unkey)
    bash "$audit/phase10/live.sh"
    python3 -B "$runner/test_dispatch.py" .
    python3 -B "$audit/phase9/queue_test.py" .
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE19_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE19_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE19_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
