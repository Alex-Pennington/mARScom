#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE40_FULL=0 PHASE40_STRICT=0 bash "$index/verify-phase40.sh" "$dest"
cd "$dest"
audit=mARScom-audit
git -C "$audit" checkout -q --detach f88a264292db559a8c5e326e63afa2c99cd28454
runner=$audit/phase41
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py" | tee phase41-results.txt
if grep -q "^Individual qualification FAIL" phase41-results.txt; then
    echo "::warning::Phase 41 individual qualification failed. See PHASE41.md and Network #6."
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
    echo '### Phase 41 individual qualification' >> "$GITHUB_STEP_SUMMARY"
    tail -4 phase41-results.txt | sed 's/^/    /' >> "$GITHUB_STEP_SUMMARY"
fi
if [[ ${PHASE41_CANDIDATE:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --check-candidate
fi
if [[ ${PHASE41_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network41 -DCMAKE_BUILD_TYPE=Release
    cmake --build network41 -j "${JOBS:-2}"
    ctest --test-dir network41 --output-on-failure
    cmake -S P/src/appliance-core -B ale-only -DCMAKE_BUILD_TYPE=Release -DPNA_ALE_ONLY=ON
    cmake --build ale-only -j "${JOBS:-2}"
    ctest --test-dir ale-only --output-on-failure
    (cd pair/G && python3 -IB tests/test_gale_key.py -k watchdog -k unkey)
    bash "$audit/phase10/live.sh"
    python3 -B "$audit/phase40/test_fresh.py" .
    python3 -B mARScom-apps/verification/workers.py .
    python3 -B mARScom-apps/verification/status.py .
    bP/appliance-core --check-services mARScom-station/plans/services --services-unlocked
    python3 -B "$audit/phase21/test_views.py" .
    python3 -B "$audit/phase19/test_dispatch.py" .
    python3 -B "$audit/phase26/test_admission.py" .
    python3 -B "$audit/phase9/queue_test.py" .
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE41_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE41_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE41_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
