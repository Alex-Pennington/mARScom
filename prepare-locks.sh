#!/bin/bash
# Minimal disposable checkout for the CPU placement runner. No radio services.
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
get_revision mARScom-audit a8a36e3c8bb56b307c8e2368a14840d85c840d1e mARScom-audit
get_revision mARScom-contracts 498c5256d43d988aa976c94b81f7e1b0a1f2ba42 contracts
get_revision mARScom-network 7934ce81e04bf40a27b383a62027a06577464a55 mARScom-network
get_revision mARScom-apps 7c7c1b05f404401d91ea33097645703f04dd8446 mARScom-apps
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
