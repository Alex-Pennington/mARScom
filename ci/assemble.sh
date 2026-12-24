#!/bin/bash
# Temporary: assemble the old pair, the new pins as committed, and the new pins with the proposed Station change.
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

git -C "$idx" worktree add -q --detach "$W/idx-raw" HEAD
if bash "$W/idx-raw/prepare-suite.sh" "$W/raw" "$W/ale" "$W/mars" > "$W/raw.log" 2>&1; then
    echo 'raw assembly passed (unexpected)'
fi
echo '--- as committed, unpatched Station:'; tail -15 "$W/raw.log"

git -C "$idx" worktree add -q --detach "$W/idx-patched" HEAD
p=$W/idx-patched
sed -i "s|^python3 -B \"\$index/station-tree.py\" \.\$|&\ngit -C station apply '$idx/ci/harness.patch'\nGIT_COMMITTER_DATE=\"@\$(sed -n 's/^epoch=//p' \"\$index/station-tree.py\") +0000\" GIT_COMMITTER_NAME=mARScom GIT_COMMITTER_EMAIL=build@localhost git -C station commit -qa --amend --no-edit|" "$p/station-assembly.sh"
cat "$p/station-assembly.sh"
for n in n1 n2; do
    if bash "$p/prepare-suite.sh" "$W/$n" "$W/ale" "$W/mars" > "$W/$n.log" 2>&1; then echo 'stale receipt accepted'; exit 1; fi
    grep -q 'index inputs changed' "$W/$n.log" || { tail -30 "$W/$n.log"; exit 1; }
    echo "CASE new assembly $n reaches the stale receipt: PASS"
done
grep -nE 'unmapped|SKIP|contract' "$W/n1.log" | head -20 || true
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
