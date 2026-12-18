#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?use a new directory}
python3 -B "$index/check-issues.py"
# Retain the full weekly catalog on the exact Phase 11 production stack.
PHASE11_FULL=${PHASE12_FULL:-0} PHASE11_STRICT=${PHASE12_STRICT:-0} \
    bash "$index/verify-phase11.sh" "$dest"
cd "$dest"
station=mARScom-station
audit=mARScom-audit
git -C "$station" checkout -q --detach 1c6fcfb8f5847017d540939dd902510cf640ddd8
git -C "$audit" checkout -q --detach df8919364b29deac1e1e7d6a5e27c3b539100d51
python3 -IB "$station/verification/test_hil.py"
python3 -IB "$station/verification/hil.py" simulate
python3 -B "$audit/phase12/test_isolate.py"
python3 -B mARScom-network/verification/replay.py . "$audit" "$audit/phase12/evidence/replay"
python3 -B "$audit/phase12/verify.py"
