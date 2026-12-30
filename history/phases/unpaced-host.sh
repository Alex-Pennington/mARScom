#!/bin/bash
# Set placement only for the new command. Never change a running station.
set -euo pipefail
if (( $# < 5 )); then
    echo "usage: $0 APPLIANCE_DIR SLICE_BINARY spread|separate|dual|split|wide foreground|client|server|writer0|writer1 COMMAND [args...]" >&2
    exit 2
fi
apps=$1
tool=$2
layout=$3
role=$4
shift 4
case "$layout" in
    spread) front=0,1 ;;
    separate) front=2 ;;
    dual|split) front=2,3 ;;
    wide) front=2,3,4 ;;
    *) echo "invalid layout" >&2; exit 2 ;;
esac
if [[ $layout != spread || $role == foreground ]]; then
    python3 -B -c 'import os,sys
required={0,1} | set(map(int,sys.argv[1].split(",")))
if not required <= os.sched_getaffinity(0) or os.sched_getscheduler(0) != os.SCHED_OTHER:
    sys.exit(f"requires normal scheduling and CPUs {sorted(required)}")' "$front"
fi
case "$layout/$role" in
    split/client) exec taskset -c 2 "$tool" "$@" ;;
    split/server) exec taskset -c 3 "$tool" "$@" ;;
    split/foreground) echo "split requires separate client and server commands" >&2; exit 2 ;;
    */foreground) exec taskset -c "$front" "$tool" "$@" ;;
    */writer0) cpu=0 ;;
    */writer1) cpu=1 ;;
    *) echo "invalid role" >&2; exit 2 ;;
esac
exec python3 -B "$apps/packaging/cpu-plan.py" --foreground "$front" --background "$cpu" --batch background -- nice -n 19 "$tool" "$@"
