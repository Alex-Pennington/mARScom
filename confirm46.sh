#!/bin/bash
# One fresh, software-only qualification on the selected durable volume.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory on durable storage}
bash "$index/prepare-confirm46.sh" "$dest"
cd "$dest"
. "$index/download-source.sh"
audit=mARScom-audit
download_source -C "$audit" fetch --quiet --depth=1 https://github.com/Alex-Pennington/mARScom-audit.git ad891a1ee89a9de4993fac074c7ff689925b0cff
git -C "$audit" checkout -q --detach ad891a1ee89a9de4993fac074c7ff689925b0cff
cmake -S P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
cmake --build bP --target appliance-core test_core test_bbs_migrate -j "${JOBS:-4}"
ctest --test-dir bP -R '^(test_core|test_bbs_migrate)$' --output-on-failure
cc -Wall -Wextra -Werror mARScom-apps/appliance/packaging/short-slice.c -o short-slice
python3 -B mARScom-apps/verification/test_slice.py ./short-slice
mkdir -m 700 timing
export TMPDIR="$PWD/timing"
kind=$(findmnt -n -o FSTYPE -T "$TMPDIR")
case "$kind" in
    tmpfs|ramfs) echo 'Choose durable storage for the SQLite and writer files.' >&2; exit 2 ;;
esac
printf 'Filesystem %s\n' "$kind"
python3 -B "$audit/phase16/window.py" "$index" storage python3 -B "$audit/phase46confirm/run.py" \
    . mARScom-apps/appliance "$index/shared-host.sh" ./short-slice > measurements.jsonl
python3 -B "$audit/phase46confirm/verify.py" --run measurements.jsonl \
    --binary bP/appliance-core | tee decisions.txt
