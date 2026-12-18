#!/bin/bash
# Apply the paired Apps/Network revisions inside a disposable verified Phase 12 tree.
set -euo pipefail
git -C mARScom-apps checkout -q --detach 4224271824008f784364c09c7eacb41015c00023
git -C mARScom-network checkout -q --detach 621c826923b65e387139d3bbfceab441afbb2bcf
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
test ! -e phase12-host
mv P phase12-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
python3 -B contracts/check.py G P
node mARScom-web/scripts/core-api.mjs check mARScom-contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
