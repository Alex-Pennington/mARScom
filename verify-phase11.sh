#!/bin/bash
# Pin the child overlays only after checking the historical assembly.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?provide a new destination}
PHASE10_FULL=0 bash "$index/verify-phase10.sh" "$dest"
cd "$dest"
git -C mARScom-network checkout -q --detach 99ed0f67565c9842548b8e2ef83d4d761e36bfd2
git -C mARScom-station checkout -q --detach cb0b0577d1c8adf4ba69e96bdb49247ccff66fbb
git -C mARScom-audit checkout -q --detach bf2b91905824753696b75c2dca1dc1ccdb3f57ce
mv P previous-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
# The deployment checker reads the index of this disposable, remote-free tree.
test -z "$(git -C pair/G remote)"
cmp mARScom-modem/tools/modem_payload.py pair/G/tools/modem_payload.py
cp mARScom-station/examples/deploy/stations/{alpha,bravo}.map pair/G/examples/deploy/stations/
git -C pair/G add tools/modem_payload.py examples/deploy/stations/{alpha,bravo}.map
python3 -B contracts/check.py G P
runner=mARScom-audit/phase11
python3 -B mARScom-network/verification/replay.py . mARScom-audit "$runner/evidence/replay"
python3 -B "$runner/test_evaluate.py"
python3 -B "$runner/evaluate.py" . "$runner/evidence" archived/extension
diff -ru "$runner/report" archived/extension
if [[ ${PHASE11_FULL:-0} == 1 ]]; then
    bash mARScom-audit/phase10/live.sh
    python3 -B mARScom-audit/phase10/audit.py . "$index/inventory" evidence report
    bash "$runner/live.sh"
    if [[ ${PHASE11_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
