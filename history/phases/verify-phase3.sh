#!/bin/sh
# Assemble from immutable revisions. Set PHASE3_BUILD=1 for CTest and PHASE3_TIME=1 for timing.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
. "$index/download-source.sh"
dest=${1:?provide a new destination directory}
sh "$index/verify-phase2.sh" "$dest"
cd "$dest"
checkout_pin() {
    download_source clone -q --no-checkout "https://github.com/Alex-Pennington/$1.git" "$1"
    git -C "$1" checkout -q --detach "$2"
    git -C "$1" remote remove origin
}
checkout_pin mARScom-modem 7af038701620950b579d2b71e99e17654d2c4c6d
checkout_pin mARScom-link c4c69c2120fc21d30ba5d6a089dfb80958f46666
python3 -B "$index/assemble-phase3.py" .
if [ "${PHASE3_BUILD:-0}" != 1 ] && [ "${PHASE3_TIME:-0}" != 1 ]; then exit 0; fi
export OPENBLAS_NUM_THREADS=1
sh mARScom-modem/build.sh .
cmake -S mARScom-link -B bG -DCMAKE_BUILD_TYPE=Release -DMARSCOM_MODEM="$PWD/mARScom-modem"
cmake --build bG -j "${JOBS:-4}"
ctest --test-dir bG --output-on-failure
python3 -IB pair/G/tests/test_ale_rlsu.py
S5066_BUILD="$PWD/bG" python3 -IB pair/G/tests/test_arq_ctl.py
if [ "${PHASE3_TIME:-0}" != 1 ]; then exit 0; fi
checkout_pin mARScom-audit d4773f981cb9cbda72a91287ea0699f128a37e71
# Keep the Phase 1 runner and its fixture pins intact. Only the build inputs change.
ln -s greybeard-ale-public G
ln -s phoenix_nest_mars P
git clone --quiet --no-hardlinks --no-checkout mARScom-contracts contracts
git -C contracts remote remove origin
git -C contracts checkout --quiet --detach effe483367bea0bcb7e43208eca92d50540f915d
for name in bench_channel appc_tx appc_rx; do ln -s "../dsp/$name" "bG/$name"; done
cmake -S pair/P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
cmake --build bP --target appliance-core -j "${JOBS:-4}"
python3 -B mARScom-audit/run.py repeat
python3 -B mARScom-audit/report.py repeat
python3 -B mARScom-audit/compare.py mARScom-audit/baseline repeat > comparison.csv
taskset -c "${LINK_CPU:-4}" python3 -B mARScom-audit/transfer.py link-result
# Compare non-timing outcomes against the archive, including both transfer series.
git -C mARScom-audit checkout -q --detach 866fc71b1bbe9be2492261bf0d712834c1f22abe
python3 -B mARScom-audit/phase3/verify.py .
