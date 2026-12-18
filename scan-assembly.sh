#!/bin/bash
# Run once inside a verified disposable Phase 17 assembly.
set -euo pipefail
git -C mARScom-network checkout -q --detach bbf4f77426e4cad7881f52ea08663429059b05b3
git -C mARScom-apps checkout -q --detach a46aec73944b758eef532647640dda22bcf453a0
git -C mARScom-audit checkout -q --detach a04cf5706d81ed7d65e534c630731351e79b547b
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
test ! -e phase17-host
mv P phase17-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
python3 -B mARScom-audit/phase15/test_timing.py
