#!/bin/bash
# Run once inside a verified disposable Phase 15 assembly.
set -euo pipefail
git -C mARScom-network checkout -q --detach 85bbdd3fe0999e29f1828185ee76cf5abded4ae3
git -C mARScom-apps checkout -q --detach 5fccfa1ab896fd66ce4aab3690e64449b486298d
git -C mARScom-audit checkout -q --detach 2dd13bbb225f0dcea0f24371646b6374c0c3ad3e
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
test ! -e phase15-host
mv P phase15-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-audit/phase15/test_timing.py
