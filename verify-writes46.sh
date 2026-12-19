#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE46_FULL=0 PHASE46_STRICT=0 PHASE46_CANDIDATE=0 bash "$index/verify-reads46.sh" "$dest"
cd "$dest"
audit=mARScom-audit
git -C "$audit" checkout -q --detach 4b25fd70a70339492ffa8b9b6672511bbed12680
git -C mARScom-apps checkout -q --detach 8a606962a2cab4b7afe012457d631b4f7bead03c
git -C mARScom-network checkout -q --detach bf680a63ca1c7f000a8689b59bb75b1474f5c692
mv P reads46-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -B contracts/check.py pair/G P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
runner=$audit/phase46writes
python3 -B "$audit/phase46confirm/test_confirm.py"
python3 -B "$audit/phase46confirm/verify.py" | tee confirmation46.txt
if grep -q '^Consecutive release qualification FAIL' confirmation46.txt; then
    echo "::warning::Consecutive release timing failed. See CONFIRM46.md and Network #6."
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
    echo '### Phase 46 consecutive release checks' >> "$GITHUB_STEP_SUMMARY"
    sed 's/^/    /' confirmation46.txt >> "$GITHUB_STEP_SUMMARY"
fi
python3 -B "$audit/phase46host/test_control.py"
python3 -B "$audit/phase46host/verify.py"
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$runner/verify.py" | tee writes46-results.txt
if grep -q "^Individual qualification FAIL" writes46-results.txt; then
    echo "::warning::Phase 46 durable writes individual qualification failed. See WRITES46.md and Network #6."
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
    echo '### Phase 46 durable writes individual qualification' >> "$GITHUB_STEP_SUMMARY"
    tail -6 writes46-results.txt | sed 's/^/    /' >> "$GITHUB_STEP_SUMMARY"
fi
if [[ ${PHASE46_CANDIDATE:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --check-candidate
fi
if [[ ${PHASE46_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network46 -DCMAKE_BUILD_TYPE=Release
    cmake --build network46 -j "${JOBS:-2}"
    ctest --test-dir network46 --output-on-failure
    cmake -S P/src/appliance-core -B ale-only -DCMAKE_BUILD_TYPE=Release -DPNA_ALE_ONLY=ON
    cmake --build ale-only -j "${JOBS:-2}"
    ctest --test-dir ale-only --output-on-failure
    (cd pair/G && python3 -IB tests/test_gale_key.py -k watchdog -k unkey)
    bash "$audit/phase10/live.sh"
    python3 -B "$audit/phase46reads/lookup.py" .
    python3 -B "$audit/phase40/test_fresh.py" .
    python3 -B mARScom-apps/verification/workers.py .
    python3 -B mARScom-apps/verification/status.py .
    bP/appliance-core --check-services mARScom-station/plans/services --services-unlocked
    python3 -B "$audit/phase21/test_views.py" .
    python3 -B "$audit/phase19/test_dispatch.py" .
    python3 -B "$audit/phase26/test_admission.py" .
    python3 -B "$audit/phase9/queue_test.py" .
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE46_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE46_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE46_STRICT:-0} == 1 ]]; then
    python3 -B "$audit/phase46confirm/verify.py" --strict
    python3 -B "$runner/verify.py" --strict
fi
