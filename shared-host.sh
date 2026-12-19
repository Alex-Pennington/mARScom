#!/bin/bash
# Launch one cooperating Linux process. No system-wide or existing task changes.
set -euo pipefail
if [[ $# -lt 4 ]]; then
    echo "Usage: $0 CORE_SOURCE split|split3|dual3|dual3-idle|compact|reserve|compact-idle foreground|background COMMAND [args...]" >&2
    exit 2
fi
# Accept the same optional command separator as cpu-plan.py.
if [[ $4 == -- ]]; then
    if [[ $# -lt 5 ]]; then exit 2; fi
    set -- "$1" "$2" "$3" "${@:5}"
fi
plan="$1/packaging/cpu-plan.py"
flags=()
case "$2" in
    split) front=0,1; back=2,3 ;;
    split3) front=0; back=1,2 ;;
    dual3) front=0,1; back=2 ;;
    dual3-idle)
        front=0,1; back=2
        if [[ $3 == background ]]; then flags=(--idle); fi ;;
    compact) front=0; back=1 ;;
    compact-idle)
        front=0; back=1
        if [[ $3 == background ]]; then flags=(--idle); fi ;;
    reserve)
        front=0,1; back=1
        if [[ $3 == foreground ]]; then
            shift 3
            # The regular planner requires disjoint masks, even for the unused role.
            exec python3 -B -c '
import os,sys
if not {0,1} <= os.sched_getaffinity(0):
    sys.exit("reserve requires CPUs 0 and 1 in the inherited mask")
os.sched_setaffinity(0,{0,1})
if os.sched_getaffinity(0)!={0,1}:
    sys.exit("reserve requires CPUs 0 and 1")
os.execvp(sys.argv[1],sys.argv[1:])' "$@"
        fi
        flags=(--batch) ;;
    *) echo "Expected split, split3, compact, reserve or compact-idle" >&2; exit 2 ;;
esac
role=$3
shift 3
exec python3 -B "$plan" --foreground "$front" --background "$back" "${flags[@]}" "$role" -- "$@"
