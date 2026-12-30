#!/bin/bash
# Software runs only. Check local timing evidence before launching a cooperating job.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
flags=()
logs=()
if [[ ${1:-} == --confirm ]]; then
    logs+=("${2:?second local crossover required}")
    flags+=(--confirm-replay "${3:?replay directory required}")
    shift 3
fi
if (( $# < 5 )); then
    echo "Usage: $0 [--confirm SECOND_JSONL REPLAY_DIR] AUDIT_DIR BUILD_DIR LOCAL_JSONL LAYOUT foreground [CORE_ARGS...] | background COMMAND [ARGS...]" >&2
    exit 2
fi
audit=$1
build=$2
log=$3
layout=$4
role=$5
shift 5
core=$build/bP/appliance-core
case $role in
    foreground) set -- "$core" "$@" ;;
    background) (( $# > 0 )) || exit 2 ;;
    *) exit 2 ;;
esac
# Idle scheduling must be requested explicitly through the layout name.
case "$layout" in compact-idle|dual3-idle) flags+=(--allow-idle) ;; esac
python3 -IB "$audit/phase33/qualify.py" --binary "$core" --require "$layout" "${flags[@]}" -- "$log" "${logs[@]}" >&2
exec bash "$index/shared-host.sh" "$build/P/src/appliance-core" "$layout" "$role" -- "$@"
