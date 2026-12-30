#!/bin/bash
# Run once inside a verified disposable Phase 20 assembly.
set -euo pipefail
git -C mARScom-network checkout -q --detach c7ad5b77406a67fb8428119ce96d995738aa61bc
git -C mARScom-apps checkout -q --detach 57dc96c5b4c7790b528807dbe74f01e91e52e878
git -C mARScom-audit checkout -q --detach b596c91f7c9572f03e1b18e1df52ba59158b0eae
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
test ! -e phase20-host
mv P phase20-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-audit/phase15/test_timing.py
