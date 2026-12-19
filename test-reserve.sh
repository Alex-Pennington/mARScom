#!/bin/bash
# This test uses disposable children only, with exactly the two CPUs in the audit.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
core=${1:?supply the assembled core source directory}
launch() {
    taskset -c 0,1 bash "$index/shared-host.sh" "$core" reserve "$@"
}
launch foreground -- python3 -c '
import os
assert os.sched_getaffinity(0)=={0,1}
assert os.sched_getscheduler(0)==os.SCHED_OTHER'
launch background -- python3 -c '
import os
assert os.sched_getaffinity(0)=={1}
assert os.sched_getscheduler(0)==os.SCHED_BATCH and os.nice(0)>=10'
if taskset -c 1 bash "$index/shared-host.sh" "$core" reserve foreground true; then
    echo "accepted an incomplete mask" >&2
    exit 1
fi
taskset -c 0,1 bash "$index/shared-host.sh" "$core" compact-idle foreground -- python3 -c '
import os
assert os.sched_getaffinity(0)=={0} and os.sched_getscheduler(0)==os.SCHED_OTHER'
taskset -c 0,1 bash "$index/shared-host.sh" "$core" compact-idle background -- python3 -c '
import os
assert os.sched_getaffinity(0)=={1} and os.sched_getscheduler(0)==os.SCHED_IDLE'
if python3 -c 'import os,sys; sys.exit(not {0,1,2}<=os.sched_getaffinity(0))'; then
    taskset -c 0-2 bash "$index/shared-host.sh" "$core" split3 foreground -- python3 -c '
import os
assert os.sched_getaffinity(0)=={0}'
    taskset -c 0-2 bash "$index/shared-host.sh" "$core" split3 background -- python3 -c '
import os
assert os.sched_getaffinity(0)=={1,2} and os.sched_getscheduler(0)==os.SCHED_OTHER'
fi
if taskset -c 0,1 bash "$index/shared-host.sh" "$core" split3 foreground true 2>/dev/null; then
    echo "accepted fewer than three CPUs" >&2
    exit 1
fi
if taskset -c 2 true 2>/dev/null; then
    for policy in dual3 dual3-idle; do
        bash "$index/shared-host.sh" "$core" "$policy" foreground -- python3 -c '
import os
assert os.sched_getaffinity(0)=={0,1} and os.sched_getscheduler(0)==os.SCHED_OTHER'
        bash "$index/shared-host.sh" "$core" "$policy" background -- python3 -c '
import os,sys
assert os.sched_getaffinity(0)=={2}
assert os.sched_getscheduler(0)==(os.SCHED_IDLE if sys.argv[1]=="dual3-idle" else os.SCHED_OTHER)' "$policy"
    done
fi
if taskset -c 0,1 bash "$index/shared-host.sh" "$core" dual3 foreground -- true 2>/dev/null; then
    exit 1
fi
