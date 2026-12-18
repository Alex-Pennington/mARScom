#!/bin/sh
# Use a fresh directory, with no remotes left on the working copies.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?provide a new destination directory}
PHASE5_BUILD=0 PHASE5_TIME=0 sh "$index/verify-phase5.sh" "$dest"
cd "$dest"
git -C mARScom-apps checkout -q --detach 421b3b262cc6340e469294d2eb60db34161f29f6
verify=mARScom-apps/verification
python3 -B "$verify/release.py" .
git -C pair/P add -u
test "$(git -C pair/P write-tree)" = c5d4ff63ad983d0954de90bc8e0e8f97f8bc5511
replay=mARScom-network/verification/replay.py
python3 -B "$replay" . mARScom-audit "$verify/results"
python3 -B "$verify/evidence.py" .
if [ "${PHASE6_BUILD:-0}" != 1 ] && [ "${PHASE6_FULL:-0}" != 1 ]; then exit 0; fi
jobs=${JOBS:-4}
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
ln -s pair/G G
ln -s pair/P P
cmake -S pair/P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
cmake --build bP -j "$jobs"
ctest --test-dir bP -j "${TEST_JOBS:-2}" --output-on-failure
python3 -B "$verify/workflows.py" . mARScom-audit > workflows.json
cmp workflows.json "$verify/workflows.json"
if [ "${PHASE6_FULL:-0}" != 1 ]; then exit 0; fi
cmake -S mARScom-link -B bG -DCMAKE_BUILD_TYPE=Release
cmake --build bG -j "$jobs" --target s5066-node s5066-channel
M110A_JOBS="$jobs" bash mARScom-modem/tools/m110a_tx/build.sh \
    "$PWD/mARScom-modem/third_party/m110-modem" "$PWD/voice-build"
export GALE_M110A_TX_FILE="$PWD/voice-build/m110a_tx_file"
export GALE_M110A_RX="$PWD/voice-build/m110a-build/bin/m110a_rx"
python3 -IB pair/G/tests/test_gale_voice.py -v
python3 -IB pair/G/tests/voice_chain_test.py --rx "$GALE_M110A_RX" \
    --tx-file "$GALE_M110A_TX_FILE" --work voice-results
python3 -B "$replay" . mARScom-audit apps-results --collect
python3 -B "$verify/loopback.py" . mARScom-audit > apps-loopback.csv
