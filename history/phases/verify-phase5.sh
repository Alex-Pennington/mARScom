#!/bin/sh
# Download immutable inputs into a fresh, remote-free workspace.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
. "$index/download-source.sh"
dest=${1:?provide a new destination directory}
PHASE4_BUILD=0 PHASE4_FULL=0 sh "$index/verify-phase4.sh" "$dest"
cd "$dest"
checkout_pin() {
    download_source clone -q --no-checkout "https://github.com/Alex-Pennington/$1.git" "$1"
    git -C "$1" checkout -q --detach "$2"
    git -C "$1" remote remove origin
}
checkout_pin mARScom-network 730857ecd998bf0bbda4864ed631f9a1e559637b
python3 -B mARScom-network/verification/assemble.py .
git -C pair/P add -u
tree=$(git -C pair/P write-tree)
test "$tree" = 924d9d750964df08468296f2496e8db4da81248a || {
    echo "Unexpected network assembly $tree" >&2
    exit 1
}
verify=mARScom-network/verification
for run in concurrent results; do
    python3 -B "$verify/replay.py" . mARScom-audit "$verify/$run"
done
if [ "${PHASE5_BUILD:-0}" != 1 ] && [ "${PHASE5_TIME:-0}" != 1 ]; then exit 0; fi
jobs=${JOBS:-4}
cmake -S mARScom-network -B network-build -DCMAKE_BUILD_TYPE=Release
cmake --build network-build -j "$jobs"
ctest --test-dir network-build --output-on-failure
cmake -S pair/P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
sh "$verify/integration.sh" bP
python3 -IB pair/G/tests/test_sis.py
if [ "${PHASE5_TIME:-0}" != 1 ]; then exit 0; fi
cmake -S mARScom-link -B bG -DCMAKE_BUILD_TYPE=Release
cmake --build bG -j "$jobs" --target s5066-node s5066-channel
ln -s pair/G G
ln -s pair/P P
python3 -B "$verify/replay.py" . mARScom-audit network-results --collect
