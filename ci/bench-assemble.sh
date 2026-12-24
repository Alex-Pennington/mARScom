#!/bin/bash
# Temporary, runs as bench.
set -euo pipefail
W=/home/bench/w
echo "umask was $(umask)"; umask 022
if [[ ${PAIR:-new} == old ]]; then
    git -C $W/idx fetch -q --depth=1 origin 0e9e9cd69bc8f015a309be52643d380deb2f39f1
    git -C $W/idx checkout -q --detach 0e9e9cd69bc8f015a309be52643d380deb2f39f1
fi
cd $W
git clone -q https://github.com/Alex-Pennington/greybeard-ale-public ale
git -C ale checkout -q 76d5c2b940365713f88582571730d332f2f2e8e6
git clone -q https://github.com/Alex-Pennington/phoenix_nest_mars mars
git -C mars checkout -q f1e2d4024907cf46389875acc77d6846b5e70cc2
ln -s $W/mars /home/bench/phoenix_nest_mars
if ! bash idx/prepare-suite.sh $W/s $W/ale $W/mars > logs/prepare.log 2>&1; then
    grep -q 'index inputs changed' logs/prepare.log || { tail -30 logs/prepare.log; exit 1; }
    python3 -IB idx/ci/receipt.py idx s
    python3 -IB idx/check-candidate.py s
    python3 -IB idx/test-candidate.py s
fi
grep -E '"(commit|core_commit)"' idx/station-candidate.json
