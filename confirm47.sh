#!/bin/bash
# Preserve the original verdict even when the separate pilot succeeds.
set -euo pipefail
umask 077
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?provide a fresh directory on durable storage}
if [[ -e "$dest" || -L "$dest" ]]; then
    echo 'Refusing to reuse an existing run directory.' >&2
    exit 2
fi
command -v ionice >/dev/null
ionice -c 3 true
status=0
bash "$index/confirm46.sh" "$dest" || status=$?
if [[ ! -s "$dest/decisions.txt" ]]; then
    echo "Setup or collection failed (exit $status). No pilot started." >&2
    exit 2
fi
cd "$dest"
if [[ "$status" == 1 ]]; then
    grep -qx 'Consecutive release qualification FAIL' decisions.txt || exit 2
elif [[ "$status" == 0 ]]; then
    grep -qx 'Consecutive release qualification PASS' decisions.txt || exit 2
else
    exit 2
fi
printf '%s\n' "$status" > qualification.exit
sha256sum bP/appliance-core > binary.sha256
export TMPDIR="$PWD/timing"
audit=mARScom-audit
python3 -B "$audit/phase16/window.py" "$index" storage python3 -B "$audit/phase47/pilot.py" \
    . mARScom-apps/appliance "$index/shared-host.sh" ./short-slice > pilot.jsonl || exit 2
python3 -B "$audit/phase47/score.py" pilot.jsonl > pilot.json || exit 2
exit "$status"
