#!/bin/bash
# Launch one new workload, never alter an existing process or station service.
set -euo pipefail
if (( $# < 5 )); then
    echo "usage: $0 APPLIANCE_DIR SLICE_BINARY spread foreground|writer0|writer1 COMMAND [args...]" >&2
    exit 2
fi
apps=$1
tool=$2
layout=$3
role=$4
shift 4
case "$layout/$role" in
    spread/foreground)
        python3 -B -c 'import os,sys
if not {0,1} <= os.sched_getaffinity(0) or os.sched_getscheduler(0) != os.SCHED_OTHER:
    sys.exit("foreground requires normal scheduling and CPUs 0,1")'
        exec taskset -c 0,1 "$tool" "$@" ;;
    spread/writer0) cpu=0 ;;
    spread/writer1) cpu=1 ;;
    *) echo "invalid layout or role" >&2; exit 2 ;;
esac
exec python3 -B "$apps/packaging/cpu-plan.py" --foreground 0,1 --background "$cpu" --batch background -- nice -n 19 "$tool" "$@"
