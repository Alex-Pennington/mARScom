#!/bin/bash
# Temporary, runs as bench: bench.sh KIND CASE... One line per finished case.
W=/home/work/w
S=$W/s/station
cd $W
umask 022
export GALE_UNIT_LOGS=$W/units

run() {  # label, command...
    local label=$1 s=$SECONDS rc
    shift
    "$@" > "logs/${label//[:\/ ]/-}.log" 2>&1
    rc=$?
    echo "CASE $label rc=$rc $((SECONDS - s))s"
    if ((rc)); then
        echo "::group::tail of $label"; tail -80 "logs/${label//[:\/ ]/-}.log"; echo '::endgroup::'
    else
        tail -4 "logs/${label//[:\/ ]/-}.log" | cut -c1-300 | sed 's/^/    | /'
    fi
    find units -type f -newer "logs/.mark" -exec grep -HE '^(Ran [0-9]+|OK|FAILED)|skipped|^(ERROR|FAIL):' {} + 2>/dev/null |
        cut -c1-260 | head -150 | sed 's/^/    u /'
    touch logs/.mark
}
case_() { run "$1" bash $W/idx/suite-harness.sh $W/s run "$1"; }
in_station() { local label=$1; shift; (cd $S && run_abs "$label" "$@"); }
run_abs() {  # like run, with the station checkout as the current directory
    local label=$1 s=$SECONDS rc log=$W/logs/${1//[:\/ ]/-}.log
    shift
    "$@" > "$log" 2>&1
    rc=$?
    echo "CASE $label rc=$rc $((SECONDS - s))s"
    ((rc)) && tail -80 "$log" || { grep -E '^(Ran |OK|FAILED)|skipped|CASE|verdict' "$log" | tail -40 | cut -c1-300 | sed 's/^/    | /'; }
}
web() {
    (cd $S/apps/gale-web && npm ci --no-audit --no-fund > $W/logs/npm.log 2>&1 &&
        npx playwright install chromium > $W/logs/browser.log 2>&1) || { tail -n 30 logs/npm.log logs/browser.log; exit 1; }
}
touch logs/.mark
kind=$1; shift
[[ $kind == web ]] && web
core_build() {
    run "browser core build" bash -c "cmake -S $W/s/station-core/P/src/appliance-core -B $W/core -DCMAKE_BUILD_TYPE=Release && cmake --build $W/core -j4 --target appliance-core"
}
# The pinned Web checkout itself, with its own build: the pair, first-start and round-trip runs.
webrun() {
    [[ -d $W/webrun ]] && return
    cp -a $W/s/mARScom-web $W/webrun
    (cd $W/webrun && npm ci --no-audit --no-fund > $W/logs/webrun-npm.log 2>&1 &&
        npx playwright install chromium > $W/logs/webrun-browser.log 2>&1 &&
        npm run build > $W/logs/webrun-build.log 2>&1) || { tail -n 30 $W/logs/webrun-*.log; exit 1; }
    git -C $W/webrun log -1 --format='CASE web under test %H'
    core_build
}
browser() {  # label, browser.py arguments after the tables
    local label=$1 log=$W/logs/browser-$1.log rc s=$SECONDS
    shift
    webrun
    (cd $W/webrun && python3 -B verification/browser.py $W/core/appliance-core \
        $W/s/station-core/P/src/appliance-core/tests/fixtures/services "$@") > $log 2>&1
    rc=$?
    echo "CASE browser $label rc=$rc $((SECONDS - s))s"
    grep -aE '^\s+(ok|x|-|✓|✘)\s+[0-9]+ |^\s+[0-9]+ (passed|failed|skipped|flaky|did not run)' $log | cut -c1-240 | sed 's/^/    | /'
    ((rc)) && { echo "::group::failures of $label"; grep -aA30 -E '^\s+[0-9]+\) ' $log | head -700; echo '::endgroup::'; }
    mkdir -p $W/logs/results-$label && cp -a $W/webrun/test-results/. $W/logs/results-$label/ 2>/dev/null
    return 0
}
for c in "$@"; do
    case $c in
    contracts-gate)
        run "contracts gate" bash -c "cd $W/s && python3 -B mARScom-contracts/check.py station station-core/P"
        run "contracts unit tests" bash -c "cd $W/s/mARScom-contracts && python3 -B -m unittest -v test_contracts test_phase2" ;;
    station-legs)
        mkdir -p $S/.t/tmp
        for t in test_standing_leg test_ale_leg test_emcon_leg; do
            in_station "station $t" env TMPDIR=$S/.t/tmp python3 -I tests/$t.py -v
        done ;;
    spec-check)
        webrun
        run "web typecheck" bash -c "cd $W/webrun && npm run typecheck"
        run "web spec names" python3 -IB $W/ci/tags.py $W/webrun ;;
    # PROPOSED Station changes, applied to the scratch copy only: the rows above stay the branch as it is.
    patched-ale-leg)
        sed -i 's/MAIN: ALE link ended: /MAIN: Last call: /' $S/tests/test_ale_leg.py
        git -C $S diff --stat
        mkdir -p $S/.t/tmp
        in_station "patched test_ale_leg" env TMPDIR=$S/.t/tmp python3 -I tests/test_ale_leg.py -v ;;
    patched-modem-pin)
        sed -i "s/^MODEM_PIN = .*/MODEM_PIN = \"$(git -C $W/s/mARScom-modem rev-parse HEAD)\"/" $S/verification/qualify_bigbrain.py
        git -C $S diff --stat
        git -C $S -c user.name=ci -c user.email=ci@example.invalid commit -qm 'scratch: modem pin' -- verification/qualify_bigbrain.py
        rm -rf $W/q
        in_station "patched qualify_bigbrain" python3 -IB verification/qualify_bigbrain.py --modem $W/s/mARScom-modem \
            --link $W/s/mARScom-link --work $W/q --report $W/logs/qualify-report-patched.json
        for t in test_bigbrain test_content_serial test_m110d_stream; do
            in_station "patched $t" env BIGBRAIN_BIN=$W/q/bin M110D_BIN=$W/q/bin APPC_BIN=$W/q/bin python3 -I tests/$t.py -v
        done ;;
    pair) browser pair pair ;;
    fresh) browser fresh fresh ;;
    roundtrip-both-ways) browser roundtrip-both-ways roundtrip --grep 'round trip both ways' ;;
    roundtrip-all) browser roundtrip-all roundtrip ;;
    pictures)
        webrun
        /bin/cp -f $W/ci/pictures.spec.ts $W/webrun/e2e-real/zz-pictures.spec.ts
        browser pictures pair --grep 'zz pictures'
        grep -aA80 -E '^--- ' $W/logs/browser-pictures.log | head -500 ;;
    ctest-station|ctest-core)
        src=$S; [[ $c == ctest-core ]] && src=$W/s/station-core/P/src/appliance-core
        run "$c configure and build" bash -c "cmake -S $src -B $W/$c -DBUILD_TESTING=ON -DCMAKE_BUILD_TYPE=Release && cmake --build $W/$c -j4"
        ctest --test-dir $W/$c -j2 --output-on-failure 2>&1 | tee logs/$c.log
        echo "CASE $c rc=${PIPESTATUS[0]}" ;;
    reencode-by-hand)
        in_station "$c" env M110D_TX=$S/local/modem-build/bin/m110d_tx M110D_RX=$S/local/modem-build/bin/m110d_rx \
            APPC_TX=$S/build/appc_tx APPC_RX=$S/build/appc_rx python3 -I tests/test_reencode_serial.py -v ;;
    summary-page-without-cluster)
        in_station "$c" env -u GREYBEARD_PI_CLUSTER python3 -IB conformance/test_summary_page.py ;;
    test_harness.py) mkdir -p $S/.t/tmp; in_station "$c" env TMPDIR=$S/.t/tmp python3 -I tests/test_harness.py -v ;;
    content-check-v) mkdir -p $S/.t/tmp; in_station "$c" env TMPDIR=$S/.t/tmp python3 -I tests/test_content_check.py -v; cat "$W/logs/$c.log" ;;
    real-decoders)
        in_station qualify_bigbrain python3 -IB verification/qualify_bigbrain.py --modem $W/s/mARScom-modem \
            --link $W/s/mARScom-link --work $W/q --report $W/logs/qualify-report.json
        for t in test_bigbrain test_content_serial test_m110d_stream; do
            in_station "real $t" env BIGBRAIN_BIN=$W/q/bin M110D_BIN=$W/q/bin APPC_BIN=$W/q/bin python3 -I tests/$t.py -v
        done ;;
    select)
        in_station "$c" python3 -IB tools/harness.py plan --paths docs/rx-events.md tools/bigbrain.py tools/gale_rx.py \
            tools/modem_verdict.py tools/content_check.py conformance/summary_page.py third_party/m110-modem/test/rx/reencode_serial.py
        cat $W/logs/select.log ;;
    cluster)
        git clone -q https://github.com/Alex-Pennington/greybeard-pi-cluster $W/cluster
        git -C $W/cluster rev-parse HEAD
        export GREYBEARD_PI_CLUSTER=$W/cluster ;;
    path-map) in_station check-path-map python3 -IB tools/harness.py check-path-map; cat logs/check-path-map.log ;;
    two-tests)
        for t in test_install_radio test_station_health; do
            in_station "direct $t" python3 -I tests/$t.py -v
        done ;;
    *) case_ "$c" ;;
    esac
done
