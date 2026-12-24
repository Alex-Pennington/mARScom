#!/bin/bash
# Temporary: assemble the old pair and the new pair twice, write the receipt, compare.
set -euo pipefail
idx=$GITHUB_WORKSPACE
W=$RUNNER_TEMP/w
mkdir -p "$W"
git clone -q https://github.com/Alex-Pennington/greybeard-ale-public "$W/ale"
git -C "$W/ale" checkout -q 76d5c2b940365713f88582571730d332f2f2e8e6
git clone -q https://github.com/Alex-Pennington/phoenix_nest_mars "$W/mars"
git -C "$W/mars" checkout -q f1e2d4024907cf46389875acc77d6846b5e70cc2
git -C "$idx" fetch -q --depth=1 origin 0e9e9cd69bc8f015a309be52643d380deb2f39f1
git -C "$idx" worktree add -q --detach "$W/idx-old" 0e9e9cd69bc8f015a309be52643d380deb2f39f1
bash "$W/idx-old/prepare-suite.sh" "$W/old" "$W/ale" "$W/mars" > "$W/old.log" 2>&1 || { tail -40 "$W/old.log"; exit 1; }
tail -3 "$W/old.log"; echo 'CASE old pair assembly: PASS'
git -C "$idx" worktree add -q --detach "$W/idx-new" HEAD
p=$W/idx-new
for n in n1 n2; do
    if ! bash "$p/prepare-suite.sh" "$W/$n" "$W/ale" "$W/mars" > "$W/$n.log" 2>&1; then
        grep -q 'index inputs changed' "$W/$n.log" || { tail -30 "$W/$n.log"; exit 1; }
        echo "CASE assembly $n reaches the stale receipt: PASS"
    fi
done
# Both receipts come from the same stale starting file.
cp "$p/station-candidate.json" "$W/stale.json"
python3 -IB "$idx/ci/receipt.py" "$p" "$W/n1" | tee "$W/r1.json"
cp "$p/station-candidate.json" "$W/station-candidate.json"
python3 -IB "$idx/ci/receipt.py" "$p" "$W/n2" > "$W/r2.json"
cmp "$W/r1.json" "$W/r2.json"; echo 'CASE two fresh assemblies give equal IDs: PASS'
for n in n1 n2; do
    python3 -IB "$p/check-candidate.py" "$W/$n"
    python3 -IB "$p/test-candidate.py" "$W/$n"
    echo "CASE check-candidate and test-candidate $n: PASS"
done
python3 -IB "$idx/ci/compare.py" "$W"
# The pair the tiers tested (PR head c518d36) against the final pair.
git -C "$idx" fetch -q --depth=1 origin c518d36861469058e2cdc45b46213637b14d2e7e
git -C "$idx" worktree add -q --detach "$W/idx-tested" c518d36861469058e2cdc45b46213637b14d2e7e
bash "$W/idx-tested/prepare-suite.sh" "$W/tested" "$W/ale" "$W/mars" > "$W/tested.log" 2>&1 || { tail -30 "$W/tested.log"; exit 1; }
for sub in station station-core/P; do
    git -C "$W/tested/$sub" ls-tree -r HEAD > "$W/a.txt"; git -C "$W/n1/$sub" ls-tree -r HEAD > "$W/b.txt"
    echo "FINAL $sub commit $(git -C "$W/n1/$sub" rev-parse HEAD) tree $(git -C "$W/n1/$sub" rev-parse 'HEAD^{tree}')"
    echo "TESTED $sub commit $(git -C "$W/tested/$sub" rev-parse HEAD) tree $(git -C "$W/tested/$sub" rev-parse 'HEAD^{tree}')"
    { diff "$W/a.txt" "$W/b.txt" || true; } | { grep '^[<>]' || true; } | cut -f2 | sort -u | sed "s|^|DIFF $sub |"
done
