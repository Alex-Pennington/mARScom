# Cloud T1 run for cand/1222-base, 2026-12-23

Verification only. No product code, test, limit or pin was changed. No radio, station or on-air test was involved.

**Status: COMPLETE.** 24 cases were in scope: 19 passed, 4 failed and 1 was stopped by instruction. Each failed case was rerun once, and each rerun gave the same first error. By cause: `t1:aqc` and `unit:radio` are test or runner bugs, `unit:rx` is this machine, and `t1:payload-modes` is a runner bug that shows only on a machine without station access. None of the four points to a fault in the product code.

## Inputs

| Item | Value |
|---|---|
| Candidate | `cand/1222-base` at `accd1f2` |
| Station ID | `fb3765b14a89428b1ee71445b4087a024f51d0e2` |
| Core ID | `4854d9be1dba761ad3b1022164b8413795a55b9c` |
| Station base | greybeard-ale-public `76d5c2b940365713f88582571730d332f2f2e8e6` |
| Core base | phoenix_nest_mars `f1e2d4024907cf46389875acc77d6846b5e70cc2` |

`prepare-suite.sh` exited 0 and printed `Offline source match fb3765b1... b8277828...` and `PASS paired release, seven negative cases and deployment bundle heads`. Both IDs match `station-candidate.json`.

## Machine

Cloud VM (KVM), 4 CPUs (Intel Xeon, 2.30 GHz), 16087 MiB RAM, no swap. Ubuntu 24.04.5, kernel 6.18.44. Python 3.12.3, NumPy 1.26.4, SciPy 1.11.4, pyserial 3.5, Node 22.24.0, Chromium headless shell 159.0.8154.112. PID 1 is not systemd.

## Results

Cases run one at a time: T0 and T1 share one test slot, and the stands share port 4101. Port 4101 was checked free before each case. Time is the wall time of the whole harness call.

| Case | Result | Time | First error |
|---|---|---|---|
| `t1:stand` | PASS | 1018 s | - |
| `t1:aqc` | **FAIL** | 2997 s | `B's message to A and A's receipt, every burst on QAF1`: one burst each way on another channel. Test-runner bug, see Findings. |
| `t1:groundzero` | PASS | 474 s | - |
| `t1:payload-modes` | **FAIL** | 129 s | `gangleri: tables not read (exit 255: ssh: Could not resolve hostname gangleri...)`: the excluded station-tables phase needs station access. The payload-mode phase passed. See Findings. |
| `t1:wwv-clock` | PASS | 31 s | - |
| `t1:standing-routing` | PASS | 457 s | - |
| `t1:emcon` | PASS | 218 s | - |
| `t1:frontend` | PASS | 36 s | - |
| `t1:lqa` | PASS | 245 s | - |
| `t1:idle-cpu` | PASS | 47 s | - |
| `t0:unit-tests` | PASS | 93 s | - |
| `t0:stub-e2e` | PASS | 267 s | - |
| `unit:rx` | **FAIL** | 380 s | `test_decode_unit_survives_a_restart_and_is_not_started_twice`: `memory.max`, `memory.high`, `cpu.idle` are `None`. This machine: no cgroup v2 memory or cpu controller. See Findings. |
| `unit:radio` | **FAIL** | 190 s | `test_week_rollover`: the returned path is the real path of the `/proc/<pid>/fd` alias that the test expects. Test and harness mismatch. See Findings. |
| `unit:controller-layers` | PASS | 12 s | - |
| `unit:harness` | PASS | 72 s | - |
| `unit:5066` | PASS | 1081 s | - |
| `unit:core-services` | PASS | 179 s | - |
| `t1:appa-tx` | PASS | 26 s | - |
| `t1:wid0-poor` | PASS | 11 s | - |
| `t1:110d-channel` | PASS | 25 s | - |
| `t1:power` | PASS | 4 s | - |
| `t1:tuner` | PASS | 0 s | - |
| `t1:110d-full` | NOT RUN (stopped) | - | Not a failure. Stopped by instruction, see Findings |
| `t1:payload-modes` rerun | **FAIL** | 129 s | Same as the first run: station tables could not be read. The payload-mode phase passed again. |
| `unit:rx` rerun | **FAIL** | 377 s | Same test and same `None` values as the first run. |
| `unit:radio` rerun | **FAIL** | 190 s | Same as the first run: `test_week_rollover`. |
| `t1:aqc` rerun | **FAIL** | 2980 s | Same as the first run: `B's message to A and A's receipt, every burst on QAF1`, second AQC pass only. |

## Findings

### `t1:aqc`: a test-runner bug, not this machine

The first error is `B's message to A and A's receipt, every burst on QAF1` in the phase "follow-on channel (#154), B calls A". Evidence: `A: 1 burst(s) on QAF1, 1 on another channel, 0 unverified`, and the same for B. The opposite direction failed the same way.

1. `tools/agent_walk.py:5105` runs the AQC phase for `--aqc` and has no `return` after it. The other single-case flags there return. The run goes on into the loopback pair, the controller stand and the reply-windows stand, then runs the AQC phase a second time in the same run directory, then ground zero, payload modes and the WWV clock. The file's own usage text says `--aqc` runs "it alone".
2. The follow-on case tells the browser test to send by writing `follow-on-go-b` in the run directory (`tools/agent_walk.py:4794`). Nothing removes the file from the first pass. The browser test waits only for the file to exist (`apps/gale-web/e2e-roundtrip/roundtrip.spec.ts:539`).
3. In the second pass the message was therefore queued at 21:57:30, before the new go file was written at 21:57:51 with the link up. The link then ended on `no activity for Twa` at 21:58:21, and the message was keyed at 21:58:23 on the calling channel.

The first AQC pass in the same call, with no old go file, passed in both directions. The missing `return` is also in the frozen base 76d5c2b9 at the same line. Expect the same failure on a1 to a4, and about 50 minutes for the case. Whole `t1` runs the AQC phase once, so it does not reach this path. The owner of the file is mARScom-web, `operator/tools/agent_walk.py`.

The rerun repeated this exactly. Both directions passed in the first AQC pass (72.8 s and 70.5 s) and failed in the second (75.3 s each), with the same burst counts.

### `t1:payload-modes`: the payload check passed, the failure is the excluded station-tables check

The only failed phase is "T1 station tables": `gangleri: tables not read (exit 255: ssh: Could not resolve hostname gangleri: Name or service not known)`, and the same for `har`. The phase that the case is named for, "T1 payload modes", passed in 58.1 s, including `key and verify every configured Compose payload mode`.

- The machine side: this VM has no SSH access to the stations and must not have it.
- The code side: `tools/agent_walk.py:5066` lists the flags that skip the shared modem and station-tables phases, and `payload_modes` is not in that list. So `--payload-modes` also runs `t1:station-tables`, which the brief leaves out. It will fail this way on any machine without station access and without an earlier copy of the tables. The harness has no option for this one target to pass `--skip-station-tables`.

### `unit:rx`: this machine has no cgroup v2 memory or CPU controller

One test failed: `test_decode_unit_survives_a_restart_and_is_not_started_twice` (39 of the 40 tests in `test_gale_rx_recorder.py` passed). `tests/test_gale_rx.py:1621` expects `memory.max`, `memory.high` and `cpu.idle` on the decode unit, and all three read `None`. The checks before it in the same test passed: one decode only, nice 19, idle I/O class, and the right unit.

`/proc/cgroups` shows `memory` on v1 hierarchy 4 and `cpu` on v1 hierarchy 1, and the only v2 controller is `hugetlb`. The VM's own supervisor holds the v1 hierarchies, so they were left alone. systemd therefore cannot create those limit files here. A host with a normal cgroup v2 setup is needed to test this line. Expect the same failure on any worker with this VM image.

### `unit:radio`: a mismatch between a test and the harness, not this machine

The first reported failure is `test_week_rollover` in `tests/test_slot_boundaries.py:27`. The two values are the same directory written two ways: the code returned `/home/user/w/s/station/.t/tmp/.../last` and the test expected `/proc/59952/fd/3/.../last`.

`tools/harness.py:449-453` gives each unit test a scratch directory through a short `/proc/<pid>/fd/<n>` alias whenever that is shorter than the real path. `scan_set.slot_now` returns the resolved path (`os.path.realpath`, `tools/scan_set.py:137-138`), and the test compares it with the unresolved alias. The scratch path here is only 31 characters, so almost any checkout path takes the alias. Expect the same failure on a1 to a4. The test needs to compare with the resolved path. The file belongs to mARScom-station.

### `t1:110d-full`: not run, stopped by instruction

The coordinator stopped this case on the owner's decision. It gives no result here, and no partial numbers are reported. The reason given: the full MIL-STD-188-110 conformance pass on the x86 cluster, 182 of 182 results, covers the modem code now on main (mARScom-modem issue #2), and this candidate does not change the modem.

A check of the pins limits that reason. This worker did not run or review the conformance pass.

- `cand/1222-base` pins mARScom-modem `0f017ce7`. Compared with `2562a8aa`, the pin on this repo's main, only the build files, README, CI and air bench tools differ. The receiver source is the same, so the candidate does not change the modem in that sense.
- The conformance work reached mARScom-modem main in `60b761e`, whose first parent is `0f017ce7`. The candidate's pin is therefore the commit just before that merge. The merge changes receiver source that this suite builds, including `src/m110d/appd_rx.h`, `src/m110d/appd_stream.h` and `api/modem_rx.cpp` under `third_party/m110-modem`. The assembled suite has the older versions of all three.

So the 182 of 182 pass is for later modem code than this candidate contains. The full 110D measurement of the candidate's own modem code is still open.

### Environment faults found and fixed before the counted run

These two attempts were stopped and are not counted. No code was changed.

1. `t1:stand` failed in 119 s with `ModuleNotFoundError` at `tools/radio_drivers.py:112`, which imports pyserial. The package list in `tools/remote_t1_host.sh` does not name `python3-serial`.
2. With only a user systemd manager, the controller refused every SIS peer: `systemd could not be asked for core-unit's control group (exit 1)`. `tools/sis.py:321` asks the system manager first, by design. The setup below boots a small real systemd in its own namespaces.

## Setup

Run as root on a machine whose PID 1 is not systemd. On a machine booted with systemd, `boot.sh` and `start-systemd.sh` are not needed. Use `cand/1222-a1` to `a4` in place of `cand/1222-base` for the other candidates. Keep the short path: some tests use Unix sockets with a 108-byte limit.

1. Packages. cmake, g++, make, git, npm and Node 22 were already on the image.

```sh
apt-get update
apt-get install -y cmake g++ make git libsqlite3-dev libssl-dev zlib1g-dev libexpat1-dev pkg-config \
  shellcheck rsync openssh-server iproute2 procps gpgv dbus-user-session lsof \
  python3-numpy python3-scipy python3-serial
```

2. Sources and assembly.

```sh
mkdir -p /home/user/w && cd /home/user/w
git clone https://github.com/Alex-Pennington/greybeard-ale-public
git -C greybeard-ale-public checkout 76d5c2b9
git clone https://github.com/Alex-Pennington/phoenix_nest_mars
git -C phoenix_nest_mars checkout f1e2d40
git clone -b cand/1222-base https://github.com/Alex-Pennington/mARScom idx
bash idx/prepare-suite.sh /home/user/w/s /home/user/w/greybeard-ale-public /home/user/w/phoenix_nest_mars
```

3. Save this as `setup-bench.sh`. It makes a non-root user, as `tools/remote_t1_host.sh` does, and writes the helper scripts. The browser is the image's own Chromium, given through the supported `GALE_CHROME` input, because the Playwright download site was not reachable. Change that path to suit the machine.

```sh
#!/bin/bash
# root: a non-root bench user (as tools/remote_t1_host.sh makes) and a minimal systemd as PID 1 in its own namespaces.
set -eu
W=/home/user/w
id bench >/dev/null 2>&1 || useradd -m -U -s /bin/bash bench
U=$(id -u bench); G=$(id -g bench); RT=/run/user/$U
ip route replace 239.192.85.0/24 dev lo
mkdir -p $W/bin; ln -sfn /usr/bin/python3.12 $W/bin/python3
ln -sfn $W/phoenix_nest_mars /home/bench/phoenix_nest_mars
cat > $W/boot.sh <<'SH'
#!/bin/bash
# runs inside: unshare --mount --pid --cgroup --ipc --fork
set -eu
mount --make-rprivate /
mount -t proc proc /proc
umount -R /sys/fs/cgroup; mount -t cgroup2 cgroup2 /sys/fs/cgroup
mount -t tmpfs -o mode=755 tmpfs /run
mount -t tmpfs -o mode=1777 tmpfs /tmp     # keep the outer /tmp away from systemd-tmpfiles
mkdir -p /run/systemd/system /run/lock
# mask everything the host image would start except D-Bus, the journal and logind
for d in /lib/systemd/system /etc/systemd/system; do
  for t in sysinit sockets timers multi-user basic graphical; do
    for u in $d/$t.target.wants/*; do
      n=$(basename "$u")
      case $n in '*'|dbus.*|systemd-journald*|systemd-logind*|*.target) ;; *) ln -sfn /dev/null /run/systemd/system/$n ;; esac
    done
  done
done
for n in systemd-remount-fs.service systemd-tmpfiles-setup.service systemd-tmpfiles-clean.timer systemd-tmpfiles-clean.service; do ln -sfn /dev/null /run/systemd/system/$n; done
exec env -i container=other PATH=/usr/sbin:/usr/bin:/sbin:/bin LANG=C.UTF-8 /lib/systemd/systemd --unit=basic.target --log-target=console --show-status=no
SH
cat > $W/start-systemd.sh <<'SH'
#!/bin/bash
W=/home/user/w
mkdir -p /sys/fs/cgroup/unified/bench
( echo $BASHPID > /sys/fs/cgroup/unified/bench/cgroup.procs
  exec setsid unshare --mount --pid --cgroup --ipc --fork bash $W/boot.sh ) >$W/systemd.log 2>&1 </dev/null &
SH
cat > $W/inside <<'SH'
#!/bin/bash
# root command inside the systemd namespaces
P=$(pgrep -f '^/lib/systemd/systemd --unit=basic.target' | head -1)
mkdir -p /sys/fs/cgroup/unified/bench/harness; echo $$ > /sys/fs/cgroup/unified/bench/harness/cgroup.procs
exec nsenter -t "$P" -m -p -C -i "$@"
SH
cat > $W/as-bench <<SH
#!/bin/bash
exec $W/inside setpriv --reuid=$U --regid=$G --init-groups env -i HOME=/home/bench USER=bench LOGNAME=bench SHELL=/bin/bash \\
 LANG=C.UTF-8 PATH=$W/bin:/opt/node22/bin:/usr/bin:/bin:/usr/sbin:/sbin XDG_RUNTIME_DIR=$RT DBUS_SESSION_BUS_ADDRESS=unix:path=$RT/bus \\
 GALE_CHROME=/opt/pw-browsers/chromium_headless_shell NODE_EXTRA_CA_CERTS=/etc/ssl/certs/ca-certificates.crt "\$@"
SH
chmod 755 $W/boot.sh $W/start-systemd.sh $W/inside $W/as-bench
```

4. Start it and check it. The last command must print nothing, which means the port is free.

```sh
bash setup-bench.sh
chown -R bench:bench s greybeard-ale-public phoenix_nest_mars
./start-systemd.sh; sleep 5
./inside systemctl start user@$(id -u bench).service
./as-bench systemd-run --user --collect --quiet --wait true && echo user manager ok
lsof -nP -iTCP:4101 -sTCP:LISTEN
```

5. Run each case with its own log. Use absolute paths, because `as-bench` changes the working directory. Copy `s/station/local/test-results/T1/last.json` after each case, because the next case overwrites it.

```sh
mkdir -p logs
./as-bench bash /home/user/w/idx/suite-harness.sh /home/user/w/s preflight t1:stand
./as-bench bash /home/user/w/idx/suite-harness.sh /home/user/w/s run t1:stand > logs/t1-stand.log 2>&1; echo $?
```

## Not tested

- `t1:station-tables` is left out by instruction.
- `t1:110d-full` was stopped by instruction and has no result.
- Nothing here is a hardware or on-air result. MELPe was not present.
