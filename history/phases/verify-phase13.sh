#!/bin/bash
# New destination only. All child checkouts are disposable local clones.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE12_FULL=0 bash "$index/verify-phase12.sh" "$dest"
cd "$dest"
bash "$index/inbox-assembly.sh"
audit=mARScom-audit
git -C "$audit" checkout -q --detach d812886a3f8e90cdd1eccf01801ec9a9c234107c
runner=$audit/phase13
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/replay"
python3 -B mARScom-network/verification/replay.py . "$audit" "$runner/evidence/repeat"
python3 -B "$runner/verify.py"
python3 -B "$runner/test_verify.py"
if [[ ${PHASE13_FULL:-0} == 1 ]]; then
    bash "$audit/phase10/live.sh"
    python3 -B "$audit/phase10/audit.py" . "$index/inventory" evidence report
    PHASE11_STRICT=${PHASE13_STRICT:-0} bash "$audit/phase11/live.sh"
    python3 -B "$audit/phase12/tails.py" . > evidence/inbox.jsonl
    python3 -B "$runner/verify.py" evidence/inbox.jsonl
    if [[ ${PHASE13_STRICT:-0} == 1 ]]; then
        python3 -c 'import json,sys; sys.exit(int(bool(json.load(open("report/summary.json"))["decisions"].get("review",0))))'
    fi
fi
