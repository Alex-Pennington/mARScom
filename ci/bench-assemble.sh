#!/bin/bash
# Temporary, runs as bench. SIDE=base takes the index pins as they are; SIDE=heads applies ci/heads.txt.
set -euo pipefail
W=/home/work/w
echo "umask was $(umask)"; umask 022
cd $W
git clone -q https://github.com/Alex-Pennington/greybeard-ale-public ale
git -C ale checkout -q 76d5c2b940365713f88582571730d332f2f2e8e6
git clone -q https://github.com/Alex-Pennington/phoenix_nest_mars mars
git -C mars checkout -q f1e2d4024907cf46389875acc77d6846b5e70cc2
ln -s $W/mars /home/bench/phoenix_nest_mars
# probe: the two new Station tests and what they import, mapped. Shows what the assembly says.
if [[ $SIDE == probe ]]; then
    for f in tests/test_install_radio.py tests/test_station_health.py tools/station_health.py scripts/station_radio.py scripts/station_values.py; do
        echo "station $f $f" >> idx/station-files.txt
    done
fi
[[ $SIDE == heads ]] && { mkdir -p heads; python3 -IB idx/ci/heads.py idx ale heads; }
if ! bash idx/prepare-suite.sh $W/s $W/ale $W/mars > logs/prepare.log 2>&1; then
    grep -E '^unmapped' logs/prepare.log || true
    grep -q 'index inputs changed' logs/prepare.log || { tail -60 logs/prepare.log; exit 1; }
    python3 -IB idx/ci/receipt.py idx s
    python3 -IB idx/check-candidate.py s
    python3 -IB idx/test-candidate.py s
fi
grep -E '^(PASS|FAIL)|passed|OK' logs/prepare.log | tail -15
grep -E '"(commit|core_commit)"' idx/station-candidate.json
cat idx/station-pins.txt
/bin/cp -f idx/station-pins.txt idx/station-files.txt idx/station-candidate.json logs/
if [[ -f idx/ci-removed.txt ]]; then /bin/cp -f idx/ci-removed.txt logs/; fi
echo "COUNT tests $(git -C s/station ls-files tests | wc -l) scripts $(git -C s/station ls-files "scripts/test_*" | wc -l)"
