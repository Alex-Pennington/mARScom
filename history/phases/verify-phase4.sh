#!/bin/sh
# Download immutable inputs into a fresh, remote-free workspace.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
. "$index/download-source.sh"
dest=${1:?provide a new destination directory}
PHASE3_BUILD=0 PHASE3_TIME=0 sh "$index/verify-phase3.sh" "$dest"
cd "$dest"
checkout_pin() {
    download_source clone -q --no-checkout "https://github.com/Alex-Pennington/$1.git" "$1"
    git -C "$1" checkout -q --detach "$2"
    git -C "$1" remote remove origin
}
checkout_pin mARScom-station ab233348b419a9954728949ba1c287df97cfa933
checkout_pin mARScom-audit 866fc71b1bbe9be2492261bf0d712834c1f22abe
ln -s mARScom-contracts contracts
python3 -B mARScom-audit/phase3/verify.py
python3 -B mARScom-station/verification/assemble.py .
if [ "${PHASE4_BUILD:-0}" != 1 ] && [ "${PHASE4_FULL:-0}" != 1 ]; then exit 0; fi
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
jobs=${JOBS:-4}
cmake -S mARScom-station -B station-build -DCMAKE_BUILD_TYPE=Release -DGALE_REPLAY_ONLY=ON \
    -DPython3_EXECUTABLE="$(command -v python3)"
cmake --build station-build -j "$jobs"
ctest --test-dir station-build --output-on-failure
cmake -S greybeard-ale-public -B reference -DCMAKE_BUILD_TYPE=Release -DGALE_REPLAY_ONLY=ON
cmake --build reference -j "$jobs" --target ale-scan ale-engine
cmake -S mARScom-link -B link-build -DCMAKE_BUILD_TYPE=Release
cmake --build link-build -j "$jobs" --target make_ale_wav
python3 -IB mARScom-station/verification/replay.py reference station-build \
    link-build/make_ale_wav mARScom-modem/tests/make_iq.py > replay.json
if [ "${PHASE4_FULL:-0}" = 1 ]; then
    sh mARScom-station/verification/integration.sh pair/G station-build
fi
