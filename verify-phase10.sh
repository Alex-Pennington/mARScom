#!/bin/bash
# Check published evidence from immutable pins or time a new release build.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?provide a new directory}
PHASE9_FULL=0 sh "$index/verify-phase9.sh" "$dest"
cd "$dest"
git -C mARScom-audit checkout -q --detach de4c280456a07ab40b55279e77beb894406227f1
runner=mARScom-audit/phase10
python3 -B "$runner/test_audit.py"
python3 -B "$runner/audit.py" . "$index/inventory" "$runner/evidence" archived
diff -ru "$runner/report" archived
if [[ ${PHASE10_FULL:-0} == 1 ]]; then
    bash "$runner/live.sh"
    args=()
    if [[ ${PHASE10_STRICT:-0} == 1 ]]; then args+=(--strict); fi
    python3 -B "$runner/audit.py" . "$index/inventory" evidence report "${args[@]}"
fi
