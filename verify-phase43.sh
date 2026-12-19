#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE42_FULL=0 PHASE42_STRICT=0 bash "$index/verify-phase42.sh" "$dest"
cd "$dest"
audit=mARScom-audit
git -C "$audit" checkout -q --detach e8764df2b0be046e928dd1d8610cbc170b94221e
git -C mARScom-apps checkout -q --detach 91b66521fb178aa17c888a63a602cc1db6c8baad
git -C mARScom-network checkout -q --detach c81c1520aa81eb8e8fa788b63bff540d779835be
mv P phase42-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py pair/G P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
runner=$audit/phase43
python3 -B "$runner/receipts.py" mARScom-network/src/store.cpp > receipts43.json
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py" | tee phase43-results.txt
if grep -q "^Individual qualification FAIL" phase43-results.txt; then
    echo "::warning::Phase 43 individual qualification failed. See PHASE43.md and Network #6."
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
    echo '### Phase 43 individual qualification' >> "$GITHUB_STEP_SUMMARY"
    tail -6 phase43-results.txt | sed 's/^/    /' >> "$GITHUB_STEP_SUMMARY"
fi
if [[ ${PHASE43_CANDIDATE:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --check-candidate
fi
if [[ ${PHASE43_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network43 -DCMAKE_BUILD_TYPE=Release
    cmake --build network43 -j "${JOBS:-2}"
    ctest --test-dir network43 --output-on-failure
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
    PHASE11_STRICT=${PHASE43_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE43_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE43_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
