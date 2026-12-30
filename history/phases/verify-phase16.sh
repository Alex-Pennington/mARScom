#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE15_FULL=0 bash "$index/verify-phase15.sh" "$dest"
cd "$dest"
bash "$index/shared-assembly.sh"
# The final commits only rename three test helpers. Require the exact
# production sources measured by the hosted job, including build files.
git -C mARScom-network checkout -q --detach 72c89b0e69ba72833bb07c4f873b1f24cd88e8a2
git -C mARScom-apps checkout -q --detach b2b4906228e210d67d0c9265dfff580efab5b0f9
mv P phase16-measured
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
diff -qr --exclude=tests phase16-measured P
python3 -B contracts/check.py G P
audit=mARScom-audit
git -C "$audit" checkout -q --detach 740f0e2f7c6f01363c0ca947a9e505126c45dd2d
runner=$audit/phase16
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$runner/test_window.py"
python3 -B "$runner/verify.py"
if [[ ${PHASE16_FULL:-0} == 1 ]]; then
    cmake -S P/src/appliance-core -B ale-only -DCMAKE_BUILD_TYPE=Release -DPNA_ALE_ONLY=ON
    cmake --build ale-only -j "${JOBS:-2}"
    ctest --test-dir ale-only --output-on-failure
    (cd pair/G && python3 -IB tests/test_gale_key.py -k watchdog -k unkey)
    bash "$audit/phase10/live.sh"
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE16_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE16_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
