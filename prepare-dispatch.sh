#!/bin/bash
# Minimal disposable checkout for the storage runner. No radio services.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
. "$index/download-source.sh"
dest=${1:?supply a new workspace directory}
mkdir "$dest"
cd "$dest"
get_revision() {
    local repo=$1 revision=$2 path=$3
    git init -q "$path"
    download_source -C "$path" fetch --quiet --depth=1 "https://github.com/Alex-Pennington/$repo.git" "$revision"
    git -C "$path" checkout -q --detach "$revision"
}
get_revision mARScom-audit f16943fd9ac9f2bd5c0fde997810fb22ffde113b mARScom-audit
get_revision mARScom-contracts 498c5256d43d988aa976c94b81f7e1b0a1f2ba42 contracts
get_revision mARScom-network ab89b6009d601595c84c067c1239290d4e6e7b9e mARScom-network
get_revision mARScom-apps a46aec73944b758eef532647640dda22bcf453a0 mARScom-apps
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
python3 -B mARScom-audit/phase17/test_storage.py
