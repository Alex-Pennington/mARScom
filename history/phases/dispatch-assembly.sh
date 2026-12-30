#!/bin/bash
# Run once inside a verified disposable Phase 18 assembly.
set -euo pipefail
git -C mARScom-network checkout -q --detach ab89b6009d601595c84c067c1239290d4e6e7b9e
git -C mARScom-apps checkout -q --detach a46aec73944b758eef532647640dda22bcf453a0
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
test ! -e phase18-host
mv P phase18-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-audit/phase15/test_timing.py
