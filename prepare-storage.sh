#!/bin/bash
# Minimal disposable checkout for the storage runner. No radio services.
set -euo pipefail
dest=${1:?supply a new workspace directory}
mkdir "$dest"
cd "$dest"
get_revision() {
    local repo=$1 revision=$2 path=$3
    git init -q "$path"
    git -C "$path" fetch --quiet --depth=1 "https://github.com/Alex-Pennington/$repo.git" "$revision"
    git -C "$path" checkout -q --detach "$revision"
}
get_revision mARScom-audit f3348ec75f5a5be5c84a41e91296f8764e60f7b2 mARScom-audit
get_revision mARScom-contracts 498c5256d43d988aa976c94b81f7e1b0a1f2ba42 contracts
get_revision mARScom-network 72c89b0e69ba72833bb07c4f873b1f24cd88e8a2 mARScom-network
get_revision mARScom-apps b2b4906228e210d67d0c9265dfff580efab5b0f9 mARScom-apps
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -B mARScom-audit/phase17/test_storage.py
