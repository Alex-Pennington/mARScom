#!/bin/bash
# Run once inside a verified disposable Phase 14 assembly.
set -euo pipefail
git -C mARScom-network checkout -q --detach 4901a1cd1a55464586114c983cf47ca3c8be5522
git -C mARScom-apps checkout -q --detach 41642e7d1a2769dc9cb0072769a7b22eccdfe3bb
git -C mARScom-audit checkout -q --detach de02016a4255b5195349f3a45062d19b33134062
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
test ! -e phase14-host
mv P phase14-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-audit/phase15/test_timing.py
