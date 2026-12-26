#!/bin/bash
# Runs as the bench user of a hosted job: assemble the published pins. The receipt in the checkout must match.
set -euo pipefail
W=/home/work/w
echo "umask was $(umask)"; umask 022
cd $W
git clone -q https://github.com/Alex-Pennington/greybeard-ale-public ale
git -C ale checkout -q 76d5c2b940365713f88582571730d332f2f2e8e6
git clone -q https://github.com/Alex-Pennington/phoenix_nest_mars mars
git -C mars checkout -q f1e2d4024907cf46389875acc77d6846b5e70cc2
ln -s $W/mars /home/bench/phoenix_nest_mars
bash idx/prepare-suite.sh $W/s $W/ale $W/mars > logs/prepare.log 2>&1 || { tail -60 logs/prepare.log; exit 1; }
grep -E '^(PASS|FAIL)|passed|OK' logs/prepare.log | tail -15
grep -E '"(commit|core_commit)"' idx/station-candidate.json
cat idx/station-pins.txt
/bin/cp -f idx/station-pins.txt idx/station-files.txt idx/station-candidate.json logs/
echo "COUNT tests $(git -C s/station ls-files tests | wc -l) scripts $(git -C s/station ls-files "scripts/test_*" | wc -l)"
