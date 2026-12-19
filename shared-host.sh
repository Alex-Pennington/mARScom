#!/bin/bash
# Launch one cooperating Linux process. No system-wide or existing task changes.
set -euo pipefail
if [[ $# -lt 4 ]]; then
    echo "Usage: $0 CORE_SOURCE split|compact foreground|background COMMAND [args...]" >&2
    exit 2
fi
plan="$1/packaging/cpu-plan.py"
case "$2" in
    split) front=0,1; back=2,3 ;;
    compact) front=0; back=1 ;;
    *) echo "Expected split or compact" >&2; exit 2 ;;
esac
role=$3
shift 3
exec python3 -B "$plan" --foreground "$front" --background "$back" "$role" -- "$@"
