#!/bin/bash
# Two untraced idle-writer passes, then a separate paired WAL diagnostic.
set -euo pipefail
umask 077
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
run=$(realpath -e "${1:?supply the completed Gangleri release directory}")
dest=${2:?supply a new directory on the same durable volume}
. "$index/download-source.sh"
[[ $(git -C "$run/mARScom-apps" rev-parse HEAD) == 8a606962a2cab4b7afe012457d631b4f7bead03c ]]
[[ $(git -C "$run/mARScom-network" rev-parse HEAD) == bf680a63ca1c7f000a8689b59bb75b1474f5c692 ]]
[[ $(wc -l < "$run/measurements.jsonl") == 64 ]]
expected=ac6d083a3dc06df3f237ff7bdf6309564942cc1c9c878706958bea933ee904d1
(cd "$run" && echo "$expected  bP/appliance-core" | sha256sum --check -)
python3 -B "$run/mARScom-apps/verification/test_slice.py" "$run/short-slice"
ionice -c 3 true
mkdir -m 700 -- "$dest"
cd "$dest"
[[ $(stat -c %d .) == $(stat -c %d "$run/timing") ]]
case $(findmnt -n -o FSTYPE -T "$PWD") in
    tmpfs|ramfs|'') echo 'Use durable storage.' >&2; exit 2 ;;
esac
export TMPDIR="$PWD"
rev=c77a77b6110a09fe5edd64f00d3568ee9840df79
git init -q audit
download_source -C audit fetch --quiet --depth=1 https://github.com/Alex-Pennington/mARScom-audit.git "$rev"
git -C audit checkout -q --detach "$rev"
cc -O2 -Wall -Wextra -Werror -fPIC -shared audit/phase48/sync.c -ldl -pthread -o sync.so
measure() {
    python3 -B audit/phase16/window.py "$index" storage python3 -B audit/phase48/collect48.py \
        "$run" "$run/mARScom-apps/appliance" "$index/shared-host.sh" "$run/short-slice" "$@"
}
measure --candidate > measurements.jsonl || exit 2
status=0
python3 -B audit/phase48/candidate.py measurements.jsonl "$run/bP/appliance-core" > decisions.txt || status=$?
cat decisions.txt
if [[ $status == 1 ]]; then
    grep -qx 'Consecutive release qualification FAIL' decisions.txt || exit 2
elif [[ $status == 0 ]]; then
    grep -qx 'Consecutive release qualification PASS' decisions.txt || exit 2
else
    exit 2
fi
echo "$status" > qualification.exit
measure --trace "$PWD/sync.so" > trace.jsonl || exit 2
python3 -B audit/phase48/analyze.py trace.jsonl > trace.json || exit 2
sha256sum measurements.jsonl decisions.txt qualification.exit trace.jsonl trace.json
exit "$status"
