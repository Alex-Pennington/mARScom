#!/bin/bash
# Public, offline subset. No invocation of harness run, SSH, or station setup.
set -euo pipefail
cd "${1:?assembled station root}"
unset MARSCOM_PRIVATE_VOICE GALE_MELPE_STREAM
mkdir -p .t
scratch=$(mktemp -d "$PWD/.t/xXXXXXX")
trap 'python3 -c "import shutil,sys; shutil.rmtree(sys.argv[1])" "$scratch"' EXIT
export HOME=$scratch TMPDIR=$scratch XDG_RUNTIME_DIR=$scratch
python3 -IB tools/harness.py check-path-map
python3 -IB tools/harness.py plan t0 t1 choice6 --stations
for test in payload slot_boundaries services deploy_station fresh_station ale_leg frames_tap frames_tap_py state_tap t6_video gale_voice harness; do
    python3 -IB "tests/test_$test.py"
done
cmake -S . -B build -DGALE_REPLAY_ONLY=ON -DCMAKE_BUILD_TYPE=Release
cmake --build build --target s5066-node s5066-channel -j "${JOBS:-2}"
S5066_BUILD=$PWD/build python3 -IB tests/test_arq_ctl.py
