#!/bin/bash
# Run in the disposable workspace created by verify-phase16.sh.
set -euo pipefail
locks=${1:?supply the shared lock directory used by all concurrent builds and stands}
audit=mARScom-audit/phase16
test -d "$locks"
test -f "$audit/window.py"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
for variant in prior candidate; do
    src=P
    if [[ $variant == prior ]]; then src=phase15-host; fi
    mkdir "$variant"
    ln -s ../G ../contracts "$variant/"
    ln -s "../$src" "$variant/P"
    python3 -B "$audit/window.py" "$locks" busy cmake -S "$src/src/appliance-core" \
        -B "$variant/bP" -DCMAKE_BUILD_TYPE=Release
    python3 -B "$audit/window.py" "$locks" busy cmake --build "$variant/bP" \
        --target appliance-core -j "${JOBS:-2}"
done
set -C
python3 -B "$audit/window.py" "$locks" time python3 -B "$audit/shared.py" prior candidate "${WORKER_CPU:-1}" > shared.jsonl
python3 -B "$audit/shared.py" shared.jsonl
