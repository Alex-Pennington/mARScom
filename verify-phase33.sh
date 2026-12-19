#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE32_FULL=0 PHASE32_STRICT=0 bash "$index/verify-phase32.sh" "$dest"
cd "$dest"
audit=mARScom-audit
git -C "$audit" checkout -q --detach 7752b405b5d21163111f488d95b0ee48c73d6178
runner=$audit/phase33
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/confirmation/replay"
python3 -B "$runner/test_results.py"
python3 -B "$runner/confirm_results.py"
python3 -B "$runner/verify.py"
# Preserve the first series and separately enforce the layouts that held up in both.
for layout in dual3 dual3-idle; do
    python3 -B "$runner/qualify.py" --cpus 3 --allow-idle --require "$layout" \
        "$runner"/evidence/{local,hosted,repeat}.jsonl
done
for layout in compact split3 dual3; do
    python3 -B "$runner/qualify.py" --cpus 3 --require "$layout" \
        "$runner"/{evidence,confirmation}/{local,hosted,repeat}.jsonl
done
if [[ ${PHASE33_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network33 -DCMAKE_BUILD_TYPE=Release
    cmake --build network33 -j "${JOBS:-2}"
    ctest --test-dir network33 --output-on-failure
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
    PHASE11_STRICT=${PHASE33_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE33_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE33_STRICT:-0} == 1 ]]; then
    rc=0
    python3 -B "$runner/verify.py" --strict || rc=1
    python3 -B "$runner/confirm_results.py" --strict || rc=1
    exit "$rc"
fi
