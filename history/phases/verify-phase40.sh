#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE39_FULL=0 PHASE39_STRICT=0 bash "$index/verify-phase39.sh" "$dest"
cd "$dest"
audit=mARScom-audit
git -C "$audit" checkout -q --detach 91ce1c5c16eb51d78ba35c07b694fa97cc2cbddd
git -C mARScom-network checkout -q --detach 7934ce81e04bf40a27b383a62027a06577464a55
git -C mARScom-apps checkout -q --detach 7c7c1b05f404401d91ea33097645703f04dd8446
git -C mARScom-web checkout -q --detach d1c2c4d912e22d0385d936e5a357c2976947c0a7
mv P phase39-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py pair/G P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
runner=$audit/phase40
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py" | tee phase40-results.txt
if grep -q "^Individual qualification FAIL" phase40-results.txt; then
    echo "::warning::Phase 40 individual qualification failed. See PHASE40.md and Network #6."
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
    echo '### Phase 40 individual qualification' >> "$GITHUB_STEP_SUMMARY"
    tail -8 phase40-results.txt | sed 's/^/    /' >> "$GITHUB_STEP_SUMMARY"
fi
if [[ ${PHASE40_CANDIDATE:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --check-candidate
fi
if [[ ${PHASE40_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network40 -DCMAKE_BUILD_TYPE=Release
    cmake --build network40 -j "${JOBS:-2}"
    ctest --test-dir network40 --output-on-failure
    cmake -S P/src/appliance-core -B ale-only -DCMAKE_BUILD_TYPE=Release -DPNA_ALE_ONLY=ON
    cmake --build ale-only -j "${JOBS:-2}"
    ctest --test-dir ale-only --output-on-failure
    (cd pair/G && python3 -IB tests/test_gale_key.py -k watchdog -k unkey)
    bash "$audit/phase10/live.sh"
    python3 -B "$runner/test_fresh.py" .
    python3 -B mARScom-apps/verification/workers.py .
    python3 -B mARScom-apps/verification/status.py .
    bP/appliance-core --check-services mARScom-station/plans/services --services-unlocked
    python3 -B "$audit/phase21/test_views.py" .
    python3 -B "$audit/phase19/test_dispatch.py" .
    python3 -B "$audit/phase26/test_admission.py" .
    python3 -B "$audit/phase9/queue_test.py" .
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE40_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE40_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE40_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
