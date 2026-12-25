#!/bin/bash
# Temporary, runs as bench: run the Web repo's own generators and write the diff as a patch.
set -euxo pipefail
W=/home/work/w
S=$W/s/station
umask 022
export HOME=/home/bench
rm -rf $W/gen && cp -a $W/s/mARScom-web $W/gen
cd $W/gen
git log -1 --format='web %H'
npm ci --no-audit --no-fund > $W/logs/npm.log 2>&1
npx playwright install chromium > $W/logs/browser.log 2>&1
node scripts/gen-testids.mjs
python3 -I tests/make_test_lang.py
GALE_SHEET_RENDER=write npx vitest run src/sheet-render.test.tsx
npx playwright test e2e/walk.spec.ts > $W/logs/walk.log 2>&1 || { tail -60 $W/logs/walk.log; echo "WALK FAILED"; }
sed 's/assert\.equal(hash\.digest(.hex.), digest, dir);/console.log("DIGEST", dir, hash.digest("hex"), "pinned", digest);/' \
    scripts/guide-page.test.mjs > scripts/zz-digest.test.mjs
node --test scripts/zz-digest.test.mjs 2>&1 | tee $W/logs/digest.log | grep DIGEST
rm scripts/zz-digest.test.mjs
# The audits read the assembled station tree: give it the files just made.
git diff --name-only | while read -r f; do
    [[ -f $S/apps/gale-web/$f ]] && /bin/cp -f "$f" "$S/apps/gale-web/$f"
done
cd $S
for a in vocab naming editable keymap simplecase; do python3 -I tools/ui_audit/$a.py || echo "AUDIT $a rc=$?"; done
git status --porcelain
for n in vocab naming editable keymap simplecase; do
    for e in json md; do /bin/cp -f docs/ui-review/$n.$e $W/gen/operator/docs/ui-review/$n.$e; done
done
cd $W/gen
git status --porcelain
git diff --binary > $W/logs/gen.patch
git diff --stat
