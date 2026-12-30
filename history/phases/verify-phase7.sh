#!/bin/sh
# Create a disposable stack. The Phase 6 script also rechecks archived Phase 1 outcomes.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
dest=${1:?provide a new destination directory}
PHASE6_BUILD=0 PHASE6_FULL=0 sh "$index/verify-phase6.sh" "$dest"
cd "$dest"
git -C mARScom-web checkout -q --detach 23cd9e0dd1f41e620827d933984db76621ea59cd
web="$PWD/mARScom-web"
mkdir -p reference/apps reference/plans/services
cp -R pair/G/apps/gale-web reference/apps/
cp pair/G/plans/services/amateur.json reference/plans/services/
python3 -B "$web/verification/stage.py" .
node "$web/scripts/core-api.mjs" check mARScom-contracts
node "$web/scripts/core-guide.mjs" check mARScom-apps
if [ "${PHASE7_BUILD:-0}" != 1 ] && [ "${PHASE7_FULL:-0}" != 1 ]; then exit 0; fi
unset GALE_WEB_URL GALE_TASK_WALK_OUT GALE_CORE_DIR VITE_GALE_PROFILE VITE_GALE_LANG
export MARSCOM_STATION="$PWD/mARScom-station" MARSCOM_LINK="$PWD/mARScom-link"
export OPENBLAS_NUM_THREADS=1 GALE_TASK_WALK_CHECK=1
for tree in reference/apps/gale-web mARScom-web; do
    (cd "$tree" && npm ci --no-audit --no-fund && npm run build)
done
diff -qr reference/apps/gale-web/dist "$web/dist"
(cd "$web/dist" && sha256sum -c ../verification/assets.sha256)
(cd "$web" && node scripts/gen-testids.mjs check && npm test -- --maxWorkers=1)
if [ "${PHASE7_FULL:-0}" != 1 ]; then exit 0; fi
(cd "$web" && npm run test:e2e -- --output=test-results/stub)
cmake -S pair/P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
cmake --build bP --target appliance-core -j "${JOBS:-4}"
browser() {
    python3 -B "$web/verification/browser.py" bP/appliance-core \
        pair/P/src/appliance-core/tests/fixtures/services "$@"
}
browser roundtrip
browser roundtrip --reference reference/apps/gale-web/dist --grep 'round trip both ways'
python3 -B "$web/verification/compare.py" > browser-times.csv
browser fresh
browser pair --grep 'no controller blocks|TRAINING on the real core: the practice|served by the core: CSP meta'
# Keep the complete historical suite available with its original failure exit status.
if [ "${PHASE7_LEGACY:-0}" = 1 ]; then browser pair; fi
