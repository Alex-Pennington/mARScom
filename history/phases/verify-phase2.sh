#!/bin/sh
# Rebuild the pinned pair in a fresh directory. Existing clones are never edited.
set -eu
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
. "$index/download-source.sh"
dest=${1:?provide a new destination directory}
mkdir -- "$dest"
cd "$dest"
checkout_pin() {
    download_source clone -q --no-checkout "https://github.com/Alex-Pennington/$1.git" "$1"
    git -C "$1" checkout -q --detach "$2"
    git -C "$1" remote remove origin
}
checkout_pin greybeard-ale-public 9e790b613d5d88330b50681082e6b70f83ca57d8
checkout_pin phoenix_nest_mars f1e2d4024907cf46389875acc77d6846b5e70cc2
checkout_pin mARScom-apps 5ba6f49ca1669f76f88b7334c497b8db3bfd4cb1
checkout_pin mARScom-web 304f3eee5d47e83175240b3ff1dc61434c6f9f12
checkout_pin mARScom-contracts 498c5256d43d988aa976c94b81f7e1b0a1f2ba42
python3 -B -m unittest discover -s mARScom-contracts
python3 -B mARScom-contracts/stage.py greybeard-ale-public phoenix_nest_mars mARScom-apps mARScom-web pair
verify_tree() {
    git -C "$1" add -A
    actual=$(git -C "$1" write-tree)
    test "$actual" = "$2" || { echo "Unexpected tree in $1: $actual" >&2; exit 1; }
    echo "$1 verified at $actual"
}
verify_tree pair/G c72577b56147de00cdaa429c29990763918d7c92
verify_tree pair/P 15e7a2a38473d3587dd30d782e9dcd9aaf82bc53
