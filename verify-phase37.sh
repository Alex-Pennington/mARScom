#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE36_FULL=0 PHASE36_STRICT=0 bash "$index/verify-phase36.sh" "$dest"
cd "$dest"
audit=mARScom-audit
git -C mARScom-apps checkout -q --detach 4cdf6be4d044fdff71729c973eebda289fb015a3
cc -Wall -Wextra -Werror mARScom-apps/appliance/packaging/short-slice.c -o short-slice
python3 -B mARScom-apps/verification/test_slice.py ./short-slice
bash "$index/test-separated.sh" mARScom-apps/appliance ./short-slice
python3 -B contracts/check.py pair/G P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
git -C "$audit" checkout -q --detach 141c2714cb21be22cb09f91d77e21c5dd539de6c
runner=$audit/phase37
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/dual/replay"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py" | tee phase37-results.txt
if grep -q "^Individual qualification FAIL" phase37-results.txt; then
    echo "::warning::Phase 37 individual qualification failed. See PHASE37.md and Network #6."
fi
if [[ -n ${GITHUB_STEP_SUMMARY:-} ]]; then
    echo '### Phase 37 individual qualification' >> "$GITHUB_STEP_SUMMARY"
    tail -8 phase37-results.txt | sed 's/^/    /' >> "$GITHUB_STEP_SUMMARY"
fi
if [[ ${PHASE37_CANDIDATE:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --check-candidate
fi
if [[ ${PHASE37_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network37 -DCMAKE_BUILD_TYPE=Release
    cmake --build network37 -j "${JOBS:-2}"
    ctest --test-dir network37 --output-on-failure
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
    PHASE11_STRICT=${PHASE37_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE37_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE37_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
