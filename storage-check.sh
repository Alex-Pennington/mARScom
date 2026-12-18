#!/bin/bash
# Run once inside a verified disposable Phase 17 workspace.
set -euo pipefail
db=${1:?supply the database directory on durable disk 1}
writer=${2:?supply the writer directory on durable disk 2}
audit=mARScom-audit/phase17
test -d "$db"
test -d "$writer"
test ! -e storage.json
python3 -B "$audit/storage.py" . "$db" --writer-dir "$writer" --preflight
cmake -S P/src/appliance-core -B bP -DCMAKE_BUILD_TYPE=Release
cmake --build bP --target appliance-core -j "${JOBS:-2}"
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1
set -C
python3 -B mARScom-audit/phase16/window.py "${LOCK_DIR:-.}" time \
    python3 -B "$audit/storage.py" . "$db" --writer-dir "$writer" > storage.json
python3 -B "$audit/report.py" storage.json --strict
