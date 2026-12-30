#!/bin/bash
# Diagnostic only. Reuse the previous release executable and write to a new directory.
set -euo pipefail
umask 077
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
run=$(realpath -e "${1:?supply the completed confirm47 directory}")
dest=${2:?supply a new directory on the same durable volume}
. "$index/download-source.sh"
[[ $(git -C "$run/mARScom-apps" rev-parse HEAD) == 8a606962a2cab4b7afe012457d631b4f7bead03c ]]
[[ $(git -C "$run/mARScom-network" rev-parse HEAD) == bf680a63ca1c7f000a8689b59bb75b1474f5c692 ]]
[[ $(wc -l < "$run/measurements.jsonl") == 64 ]]
(cd "$run" && sha256sum --check binary.sha256)
python3 -B "$run/mARScom-apps/verification/test_slice.py" "$run/short-slice"
ionice -c 3 true
mkdir -m 700 -- "$dest"
cd "$dest"
[[ $(stat -c %d .) == $(stat -c %d "$run/timing") ]]
case $(findmnt -n -o FSTYPE -T "$PWD") in
    tmpfs|ramfs|'') echo 'Use durable storage.' >&2; exit 2 ;;
esac
export TMPDIR="$PWD"
rev=c6c96ba213c453539216df62c9a494ac7faf5a79
git init -q audit
download_source -C audit fetch --quiet --depth=1 https://github.com/Alex-Pennington/mARScom-audit.git "$rev"
git -C audit checkout -q --detach "$rev"
python3 -B audit/phase16/window.py "$index" storage python3 -B audit/phase47/pilot.py --extended \
    "$run" "$run/mARScom-apps/appliance" "$index/shared-host.sh" "$run/short-slice" > extended.jsonl
python3 -B audit/phase47/extended.py extended.jsonl > extended.json
sha256sum extended.jsonl extended.json
