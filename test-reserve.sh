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
