#!/bin/bash
# Build a local release without fetching or writing either legacy repository.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
. "$index/download-source.sh"
[[ $# == 3 ]] || { echo "usage: $0 NEW_DIRECTORY PUBLIC_STATION_BASE CORE_BASE" >&2; exit 2; }
station=$(realpath -e "$2")
core=$(realpath -e "$3")
mkdir "$1"
cd "$1"
ln -s "$station" greybeard-ale-public
ln -s "$core" phoenix_nest_mars
while read -r repo sha; do
    git init -q "$repo"
    download_source -C "$repo" fetch -q --depth=1 "https://github.com/Alex-Pennington/$repo.git" "$sha"
done < "$index/station-pins.txt"
bash "$index/station-assembly.sh"
python3 -IB "$index/check-candidate.py" .
python3 -IB "$index/test-candidate.py" .
# The run records name the release from these copies. The recorder checks the checkout against them itself.
cp "$index/station-candidate.json" "$index/station-pins.txt" .
