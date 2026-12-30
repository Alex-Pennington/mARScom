#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
layouts=(separate dual split)
if python3 -c "import os,sys; sys.exit(int(4 not in os.sched_getaffinity(0)))"; then layouts+=(wide); fi
for layout in "${layouts[@]}"; do
    roles=(foreground)
    if [[ $layout == split ]]; then roles=(client server); fi
    for role in "${roles[@]}" writer0 writer1; do
        bash "$index/unpaced-host.sh" "$1" "$2" "$layout" "$role" python3 -B -c '
import os,sys
role,layout=sys.argv[1:]
expected={"foreground":{2} if layout=="separate" else {2,3,4} if layout=="wide" else {2,3},
          "server":{3},"client":{2},"writer0":{0},"writer1":{1}}
assert os.sched_getaffinity(0)==expected[role]
if role.startswith("writer"):
    assert os.sched_getscheduler(0)==os.SCHED_BATCH and os.nice(0)==19
else:
    assert os.sched_getscheduler(0)==os.SCHED_OTHER
' "$role" "$layout"
    done
done
for bad in 'reserve foreground' 'split foreground' 'dual client'; do
    read -r layout role <<<"$bad"
    if bash "$index/unpaced-host.sh" "$1" "$2" "$layout" "$role" true 2>/dev/null; then exit 1; fi
done
if taskset -c 0,1 bash "$index/unpaced-host.sh" "$1" "$2" separate foreground true 2>/dev/null; then exit 1; fi
if taskset -c 0,1,2 bash "$index/unpaced-host.sh" "$1" "$2" dual writer0 true 2>/dev/null; then exit 1; fi
if taskset -c 0,1,2,3 bash "$index/unpaced-host.sh" "$1" "$2" wide foreground true 2>/dev/null; then exit 1; fi
