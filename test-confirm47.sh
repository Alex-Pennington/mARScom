#!/bin/bash
# Exercise the wrapper's exit contract with synthetic collector and scorer stubs.
set -euo pipefail
index=$(CDPATH='' cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT
cp "$index/confirm47.sh" "$scratch/"
cd "$scratch"
cat > confirm46.sh <<'STUB'
set -eu
[[ $(umask) == 0077 ]]
mkdir -p "$1/bP" "$1/timing"
cd "$1"
[[ $1 != setup ]] || exit 1
touch bP/appliance-core
if [[ $1 == missed ]]; then
    echo 'Consecutive release qualification FAIL' > decisions.txt
    exit 1
fi
echo 'Consecutive release qualification PASS' > decisions.txt
STUB
cat > python3 <<'STUB'
#!/bin/bash
[[ "$PWD" != */diagnostic-failure ]] || exit 1
echo '{}'
STUB
chmod +x python3
export PATH="$scratch:$PATH"
expect() {
    local rc=0
    bash confirm47.sh "$1" || rc=$?
    [[ "$rc" == "$2" ]]
}
umask 002
expect setup 2
[[ ! -e setup/pilot.jsonl ]]
expect passed 0
expect missed 1
[[ $(cat missed/qualification.exit) == 1 && -s missed/pilot.json ]]
expect diagnostic-failure 2
expect passed 2
