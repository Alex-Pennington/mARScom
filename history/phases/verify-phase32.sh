#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
. "$index/download-source.sh"
PHASE31_FULL=0 PHASE31_STRICT=0 bash "$index/verify-phase31.sh" "$dest"
cd "$dest"
git -C mARScom-network checkout -q --detach 7fc4008890a1d983450c3761a83bff8e629d77d1
mv P phase31-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
diff -qr phase31-host/src/appliance-core/src P/src/appliance-core/src
# Historical replay ends here. Check the pair that this index pins now.
bash "$index/../../prepare-suite.sh" suite-now greybeard-ale-public phoenix_nest_mars
bash "$index/../../suite-harness.sh" suite-now plan t0 t1
(cd suite-now/station && mkdir -p .t/tmp && TMPDIR=$PWD/.t/tmp python3 -IB tests/test_fresh_station.py SuiteSync OneStationT2)
# Compare Phase 32 with the last index whose pins hold the Phase 32 core.
git init -q index32
download_source -C index32 fetch -q --depth=1 https://github.com/Alex-Pennington/mARScom.git c12a1fef0c5abf3122f579cd4069558b03f082e0
git -C index32 checkout -q --detach FETCH_HEAD
bash index32/prepare-suite.sh suite32 greybeard-ale-public phoenix_nest_mars
diff -qr P/src/appliance-core suite32/station-core/P/src/appliance-core
test -L pair/G
mv pair/G pair/phase30-G
ln -s ../suite32/station pair/G
python3 -B contracts/check.py pair/G P
bash index32/suite-harness.sh suite32 plan t0 t1
(cd suite32/station && mkdir -p .t/tmp && TMPDIR=$PWD/.t/tmp python3 -IB tests/test_fresh_station.py SuiteSync OneStationT2)
bash "$index/test-reserve.sh" P/src/appliance-core
audit=mARScom-audit
git -C "$audit" checkout -q --detach e2b09e7058b24e1541471fd1d3301a04fb602903
runner=$audit/phase32
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B "$runner/test_results.py"
python3 -B "$runner/verify.py"
if [[ ${PHASE32_FULL:-0} == 1 ]]; then
    python3 -B "$audit/phase25/calibrate.py"
    cmake -S mARScom-network -B network32 -DCMAKE_BUILD_TYPE=Release
    cmake --build network32 -j "${JOBS:-2}"
    ctest --test-dir network32 --output-on-failure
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
    PHASE11_STRICT=${PHASE32_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$audit/phase13/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE32_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
if [[ ${PHASE32_STRICT:-0} == 1 ]]; then
    python3 -B "$runner/verify.py" --strict
fi
