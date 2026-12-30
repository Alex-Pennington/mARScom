#!/bin/sh
# Fresh source assembly plus archived evidence, or two fresh runs with PHASE9_FULL=1.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?supply a new directory}
PHASE8_FULL=0 sh "$index/verify-phase8.sh" "$dest"
cd "$dest"
git -C mARScom-network checkout -q --detach 666586fe42e57ff54a366a5343c86ec6de0ab712
git -C mARScom-apps checkout -q --detach 2c3132bf495842ddd3faa3c7066713915745e20a
git -C mARScom-audit checkout -q --detach 1e909c04d5bf4497d5e2edc2e2158ef6d44dfd14

# Preserve pair/P as the comparison host. Build the candidate exclusively from child repos.
ln -s pair/G G
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
audit=mARScom-audit/phase9
old=mARScom-audit/phase8
replay=mARScom-network/verification/replay.py
verify_times() {
    for run in replay repeat; do
        python3 -B "$replay" . mARScom-audit "$1/$run"
    done
    python3 -B "$audit/check.py" "$1" mARScom-apps/verification/native.csv
}
verify_times "$audit"
python3 -B "$audit/test_check.py"
python3 -B "$old/check.py" "$audit/runs" mARScom-apps/verification/native.csv
if [ "${PHASE9_FULL:-0}" != 1 ]; then exit 0; fi
: "${GALE_CHROME:?set GALE_CHROME to a local Chromium executable}"
export GALE_CHROME OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
jobs=${JOBS:-2}
mkdir control
ln -s ../pair/P control/P
cmake -S control/P/src/appliance-core -B control/bP -DCMAKE_BUILD_TYPE=Release
cmake --build control/bP -j "$jobs" --target appliance-core
cmake -S P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
cmake --build bP -j "$jobs"
ctest --test-dir bP -j 2 --output-on-failure
cmake -S mARScom-link -B bG -DCMAKE_BUILD_TYPE=Release
cmake --build bG -j "$jobs" --target s5066-node s5066-channel ale-link
M110A_JOBS="$jobs" bash mARScom-modem/tools/m110a_tx/build.sh \
    "$PWD/mARScom-modem/third_party/m110-modem" "$PWD/bin"
cmake --build bin/m110a-build -j "$jobs" --target m110_lan
ln -s m110a-build/bin/m110_lan bin/m110_lan
for exe in s5066-node s5066-channel ale-link; do ln -s "../bG/$exe" bin/; done
(cd mARScom-web && npm ci --no-fund --no-audit && npm run build && cd dist && sha256sum -c ../verification/assets.sha256)
python3 -B "$audit/queue_test.py" .
python3 -B mARScom-apps/verification/workflows.py . mARScom-audit > workflows.json
cmp workflows.json mARScom-apps/verification/workflows.json

mkdir fresh
ln -s ../contracts control/contracts
python3 -B mARScom-apps/verification/loopback.py control mARScom-audit > fresh/control.csv
python3 -B mARScom-apps/verification/loopback.py control mARScom-audit > fresh/reference.csv
python3 -B "$audit/offsets.py" control > fresh/control-offsets.csv
python3 -B "$audit/offsets.py" . > fresh/candidate-offsets.csv
for run in replay repeat; do
    python3 -B "$replay" . mARScom-audit "fresh/$run" --collect
done
verify_times fresh
browser() {
    python3 -B mARScom-web/verification/browser.py bP/appliance-core \
        P/src/appliance-core/tests/fixtures/services "$@"
}
browser roundtrip --grep 'round trip both ways'
browser pair --grep 'no controller blocks'
for mode in pair relay traffic; do
    python3 -IB "$old/stand.py" pair/G bP/appliance-core bin mARScom-web "fresh/runs/$mode" "$mode"
done
python3 -B "$old/check.py" fresh/runs mARScom-apps/verification/native.csv mARScom-web/test-results/pair/report.json
