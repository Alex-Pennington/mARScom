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
get_revision mARScom-audit a7f1bc51ede2cae226db5281679a700a922cd87b mARScom-audit
get_revision mARScom-contracts 498c5256d43d988aa976c94b81f7e1b0a1f2ba42 contracts
get_revision mARScom-network ab8b11eadebcefe56c3dd29ea51cd74a4fd64d19 mARScom-network
get_revision mARScom-apps f1a966e0e4d0afddc0fb7ed578de4f58dde26952 mARScom-apps
python3 -B mARScom-apps/assemble.py mARScom-network contracts P/src/appliance-core
cmp mARScom-apps/appliance/src/store.cpp mARScom-network/src/store.cpp
