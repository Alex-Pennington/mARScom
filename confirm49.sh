#!/bin/bash
# Two split-device passes followed by 32 same/split trace pairs.
set -euo pipefail
# Keep generated fixtures private even on a group-writable development host.
umask 077
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory on durable storage}
writer=$(realpath -e -- "${2:?supply existing independent writer scratch directory}")
parent=$(realpath -e -- "$(dirname -- "$dest")")
[[ -d "$writer" && -w "$writer" && -x "$writer" ]]
for root in "$writer" "$parent"; do
    case "$root/" in /srv/greybeard-store/*) exit 2 ;; esac
    if mountpoint -q /srv/greybeard-store; then
        [[ $(stat -c %d "$root") != $(stat -c %d /srv/greybeard-store) ]] || exit 2
    fi
    case $(findmnt -n -o FSTYPE -T "$root") in
        ext4|xfs) ;;
        *) echo 'Need ext4 or XFS scratch filesystems' >&2; exit 2 ;;
    esac
done
[[ $(stat -c %d "$parent") != $(stat -c %d "$writer") ]] || exit 2
bash "$index/prepare-confirm46.sh" "$dest"
cd "$dest"
. "$index/download-source.sh"
audit=mARScom-audit
download_source -C "$audit" fetch --quiet --depth=1 https://github.com/Alex-Pennington/mARScom-audit.git ffbad7765fb375ff3e52d3f7beaa646ea50f3ad9
git -C "$audit" checkout -q --detach ffbad7765fb375ff3e52d3f7beaa646ea50f3ad9
runner="$audit/phase49/storage49.py"
python3 -B "$runner" inventory "$PWD" "$writer" > devices.json
cmake -S P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
cmake --build bP --target appliance-core test_core test_bbs_migrate -j "${JOBS:-4}"
ctest --test-dir bP -R '^(test_core|test_bbs_migrate)$' --output-on-failure
cc -Wall -Wextra -Werror mARScom-apps/appliance/packaging/short-slice.c -o short-slice
python3 -B mARScom-apps/verification/test_slice.py ./short-slice
mkdir -m 700 timing
export TMPDIR="$PWD/timing"
cc -O2 -Wall -Wextra -Werror -fPIC -shared "$audit/phase48/sync.c" -ldl -pthread -o sync.so
digest=$(sha256sum bP/appliance-core | cut -d' ' -f1)
echo "$digest" > binary.sha256
measure() {
    python3 -B "$audit/phase16/window.py" "$index" storage python3 -B "$runner" "$1" "$writer" "$index/shared-host.sh"
}
measure release > measurements.jsonl || exit 2
status=0
python3 -B "$audit/phase46confirm/verify.py" --run measurements.jsonl --binary bP/appliance-core > decisions.txt || status=$?
cat decisions.txt
if [[ $status == 1 ]]; then
    grep -qx 'Consecutive release qualification FAIL' decisions.txt || exit 2
elif [[ $status == 0 ]]; then
    grep -qx 'Consecutive release qualification PASS' decisions.txt || exit 2
else
    exit 2
fi
echo "$status" > qualification.exit
measure trace > trace.jsonl || exit 2
[[ $(sha256sum bP/appliance-core | cut -d' ' -f1) == "$digest" ]] || exit 2
source_hash=$(sha256sum measurements.jsonl | cut -d' ' -f1)
python3 -B "$runner" review "$digest" "$source_hash" > report.json || exit 2
sha256sum binary.sha256 devices.json measurements.jsonl decisions.txt qualification.exit trace.jsonl report.json | tee SHA256SUMS
exit "$status"
