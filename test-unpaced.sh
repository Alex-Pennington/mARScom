#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
for role in foreground writer0 writer1; do
    bash "$index/unpaced-host.sh" "$1" "$2" spread "$role" python3 -B -c '
import os,sys
role=sys.argv[1]
if role=="foreground":
    assert os.sched_getaffinity(0)=={0,1}
    assert os.sched_getscheduler(0)==os.SCHED_OTHER
else:
    assert os.sched_getaffinity(0)=={int(role[-1])}
    assert os.sched_getscheduler(0)==os.SCHED_BATCH and os.nice(0)==19
' "$role"
done
if bash "$index/unpaced-host.sh" "$1" "$2" reserve foreground true 2>/dev/null; then exit 1; fi
