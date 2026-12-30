#!/bin/bash
# Inside a fresh Phase 21 workspace. Keep the old core for comparison.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
bash "$index/history/phase30/station-assembly.sh"
# Keep the historical Phase 22 and 23 core paired with its Network revision.
git -C mARScom-network checkout -q --detach 500343fd5e3026872b269e2271a728017a3a42b6
git -C mARScom-apps checkout -q --detach fe2d33ce420f89723d2ac628eb5af1dde54e0385
mv P phase21-host
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -B contracts/check.py station P
node mARScom-web/scripts/core-api.mjs check contracts
node mARScom-web/scripts/core-guide.mjs check mARScom-apps
