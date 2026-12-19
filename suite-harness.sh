#!/bin/bash
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
root=$(realpath -e "${1:?supply assembly directory}")
shift
for key in GALE_DEPLOY_COMMIT GALE_PIN_TREE GALE_CORE_SAGA_REPO GALE_CORE_BIN GALE_CORE_SERVICES CI_CORE_REPO GALE_DEV_BRANCH; do
    if [[ -v $key ]]; then echo "Conflicting override $key" >&2; exit 2; fi
done
for arg in "$@"; do
    if [[ $arg == --remote ]]; then echo 'Remote archives are outside this release' >&2; exit 2; fi
done
python3 -IB "$index/check-candidate.py" "$root"
cd "$root/station"
export GALE_NO_TABLE=1
case ${1:-} in run|gate) set -- "$@" --no-reuse --no-table ;; esac
exec python3 -IB tools/harness.py "$@"
