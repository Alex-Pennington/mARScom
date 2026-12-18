#!/bin/sh
# Assemble without writing to any source remote. PHASE8_FULL adds fresh binaries and simulated air.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?provide a new destination directory}
PHASE7_BUILD=0 PHASE7_FULL=0 sh "$index/verify-phase7.sh" "$dest"
cd "$dest"
git -C mARScom-audit checkout -q --detach 8857145fd151764d0bcd6452c4ff2084145ec45e
git -C mARScom-web checkout -q --detach 32de45fdc57f9cf7448a2995df64e47db33ca2b0
# The Phase 8 Web change must only add coverage.
test "$(git -C mARScom-web diff --name-only 23cd9e0dd1f41e620827d933984db76621ea59cd HEAD)" = e2e-roundtrip/controller.spec.ts
audit=mARScom-audit/phase8
replay=mARScom-network/verification/replay.py
for trial in replay repeat; do
    python3 -B "$replay" . mARScom-audit "$audit/$trial"
done
python3 -B "$audit/check.py" "$audit/results" mARScom-apps/verification/native.csv
python3 -B "$audit/test_check.py"
if [ "${PHASE8_FULL:-0}" != 1 ]; then exit 0; fi
: "${GALE_CHROME:?set GALE_CHROME to an installed Chromium executable}"
export GALE_CHROME OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
jobs=${JOBS:-2}
ln -s pair/G G
ln -s pair/P P
cmake -S pair/P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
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
python3 -B "$replay" . mARScom-audit fresh-replay --collect
python3 -B mARScom-web/verification/browser.py bP/appliance-core \
    pair/P/src/appliance-core/tests/fixtures/services pair --grep 'no controller blocks'
for mode in pair relay traffic; do
    python3 -IB "$audit/stand.py" pair/G bP/appliance-core bin mARScom-web "runs/$mode" "$mode"
done
python3 -B "$audit/check.py" runs mARScom-apps/verification/native.csv mARScom-web/test-results/pair/report.json
