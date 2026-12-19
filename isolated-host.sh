#!/bin/bash
# Both roles must use the same build, evidence, original layout and writer floors.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
if (( $# < 7 )); then
    echo "Usage: $0 AUDIT BUILD FIRST_LOG SECOND_LOG REPLAY OLD_LAYOUT foreground [ARGS...] | background COMMAND [ARGS...]" >&2
    exit 2
fi
audit=$1
build=$2
first=$3
second=$4
replay=$5
old=$6
role=$7
shift 7
core=$build/bP/appliance-core
case $role in
    foreground) set -- "$core" "$@" ;;
    background) (( $# > 0 )) || exit 2 ;;
    *) exit 2 ;;
esac
layout=$(python3 -IB "$audit/phase34/select_layout.py" --min-syncs "${MARSCOM_MIN_SYNCS:-0}" \
    --min-cpu-mib "${MARSCOM_MIN_CPU_MIB:-0}" -- "$core" "$replay" "$old" "$first" "$second")
echo "Isolating $role from $old to $layout" >&2
exec bash "$index/shared-host.sh" "$build/P/src/appliance-core" "$layout" "$role" -- "$@"
