# Cloud run for cand/1223-all, 2026-12-23

Verification only. No product code, test or limit was changed. No radio, station or on-air test was involved.

**Status: COMPLETE. All 11 cases of this worker are finished. The other 13 cases are in `verify/cloud-combined2-1223`.****

## Inputs

| Item | Value |
|---|---|
| Candidate | `cand/1223-all` at `4dca27d` (a test candidate, never a release) |
| Station ID | `4d5ad669e121db2fc4959a2da0fe7b125602f85a`, tree `6c35d6adb2bd24af321a5595d8c744f49e49148a` |
| Core ID | `874ccc99bce3177d945bd643dd570c7ddcdc1161`, tree `666be59e3c5f7e7b6fb8d5d47b80a3cf1216f32e` |
| Station base | greybeard-ale-public `76d5c2b940365713f88582571730d332f2f2e8e6` |
| Core base | phoenix_nest_mars `f1e2d4024907cf46389875acc77d6846b5e70cc2` |
| Compared with | PR #29, `cand/1222-base` at `accd1f2` |

| Child | Pin | What it is |
|---|---|---|
| mARScom-station | `6a533bbe72da3babd1db4a2189f18713a38f5c1b` | new head of `fix/14-mover-unit`; contains Station main `8aece06` |
| mARScom-web | `66510ed807f2447bd6b01328470e82cb00d8f65e` | main |
| mARScom-network | `2305dfa7c5c5d828a21d0a29cf230aaf96b6f9e3` | main |
| mARScom-apps | `4e995bfba73926156f67c17e402ee884b4362af0` | main |
| mARScom-link | `1d8ad137de130b47bdbf216404d180f5545ff232` | main |
| mARScom-modem | `60b761e02412290ef3103170ef14234890f1d859` | main |
| mARScom-audit | `2cdc1397ca95ef3921ff723847f00156e42f16c9` | main |
| mARScom-contracts | `498c5256d43d988aa976c94b81f7e1b0a1f2ba42` | main |

`prepare-suite.sh` exited 0 in two fresh directories with the same IDs. Both printed `Offline source match 4d5ad669... 50a6129d...` and `PASS paired release, seven negative cases and deployment bundle heads`.

## Not in this candidate: the Modem Appendix C changes

**This candidate does not hold all of the day's merged fixes.** The Modem merge `60b761e` also changes `third_party/m110b-appc` (MIL-STD-188-110B Appendix C receiver). Those changes are left out, so the suite tested the older Appendix C receiver of the frozen base.

- The new `appc_rx.cpp` needs three new files: `turbo.cpp`, `chanest.cpp` and `paramchan.cpp`.
- The assembled tree builds `appc` from its root `CMakeLists.txt`, lines 184-186, which names each source file. That file comes from the frozen base, has no owner in `station-files.txt`, and does not name the new files. With map lines alone, `appc_rx` would not link.
- A release that is to hold this change needs an owner for the root `CMakeLists.txt` with the three files added. That is a product change, so it was not made here.

Also not in it, and older than this day: Link `src/ale_rx.cpp` and `src/ale_receiver.h` (2026-12-21, `9d73471` and `3e2d20c`) differ from the frozen base copy and have no map line. Main and every `cand/1222-*` branch have the same gap.

## Lines in station-files.txt

The assembly copies only the files that `station-files.txt` names. Any other file of the station tree stays at the frozen base copy, with no warning. A pin alone therefore does not bring in a changed file without a line.

| Lines | Files | Why |
|---|---|---|
| 5 | Station `docs/bigbrain.md`, `receiver-inventory.md`, `receiver-replay.md`, `station-controller.md`, `rx-scheduler.md` | as in `cand/1222-base` |
| 5 | Station `tests/test_frames_record.py`, `tools/capture_events.py`, `tools/frames_gate.mjs`, `tools/frames_record.py`, `tools/kiosk_shot.py` | as in `cand/1222-a2` (station#37) |
| 1 | Station `docs/t6-video.md` | new file, Station PR #60 |
| 1 changed | `docs/test-procedure.md`: owner `audit` to `station` | Audit already had a line for this path, with the old text. A second line stops the assembly ("invalid or duplicate overlay") |
| 17 | Web: `src/screens/steps/Steps.tsx`, `steps.test.tsx`, `src/core/calls.ts`, `steps.ts`, `stub-steps.ts`, `src/testid.gen.ts`, `e2e/steps.spec.ts`, and the `frame.json` and `settings.json` files under `lang/`, `sheets/` and `tests/test-lang/` | the dummy-load clear fix, Web PR #13. Without them the fix is absent |
| 3 | Link `third_party/openALE`: `README.md`, `include/Modem/ale2g_modem.h`, `src/Modem/ale2g_modem.cpp` | the tone filter change, Link PR #10. Without them it is absent |
| 32 | Modem `third_party/m110-modem`: every file changed or added between `0f017ce` and `60b761e` | the 110A and 110D receiver changes. Without them the new `tests/test_live_110a.py` and `tools/content_check.py` would run against the old modem |

No line was needed for Apps and Network. `mARScom-apps/assemble.py` copies the whole Apps `appliance` directory, new tests included, and the Network files listed in `verification/files.txt`. The new Network tests `test_sis_sender.cpp` and `check_amateur_table.cmake` run only in Network's own build and are not in this candidate.

Left out because `tools/harness_targets.json` has no entry for them, so a line fails `check-path-map`: Station `tests/test_bigbrain.py`, `test_m110d_stream.py`, `test_fresh_sibling.py`, `tools/bigbrain.py`; Link `tests/ale_rx_timing_test.py`, `ale_goertzel_test.cpp`; Modem `tests/test_air.py`, `tools/air.py`, the new `conformance/` directory and its tests. No case here runs them.

## Machine

Cloud VM, 4 CPUs (Intel Xeon, 2.30 GHz), 16087 MiB RAM, no swap. Ubuntu 24.04.5, kernel 6.18.44. Python 3.12.3, NumPy 1.26.4, SciPy 1.11.4, pyserial 3.5, Node 22.24.0, Chromium headless shell 159.0.8154.112. It is the same kind of machine as in PR #29. The setup is the one in that PR's report, with `openssh-client` also named. The real systemd runs in its own namespaces. The station names do not resolve on this machine.

## Results

Cases run one at a time, `unit:rx` first. The coordinator moved the last 13 cases to a second worker on its own machine, on the same candidate. Time is the wall time of the whole harness call. "Known" means the same failure as on base in PR #29, which is not rerun.

| Case | Result | Time | Rerun | First error |
|---|---|---|---|---|
| `unit:rx` | **FAIL** | 384 s | no, known | `test_decode_unit_survives_a_restart_and_is_not_started_twice`: `memory.max`, `memory.high`, `cpu.idle` are `None`. Same as base: this machine has no cgroup v2 memory or CPU controller. |
| `t1:stand` | PASS | 1116 s | - | - |
| `t1:aqc` | **FAIL** | 3000 s | no, known | `B's message to A and A's receipt, every burst on QAF1`, in the second AQC pass. Same as base. |
| `t1:groundzero` | PASS | 474 s | - | - |
| `t1:payload-modes` | **FAIL** | 137 s | no, known | `T1 station tables`: the station names do not resolve, so no table was read. Same as base: the phase needs station access. |
| `t1:wwv-clock` | PASS | 31 s | - | - |
| `t1:standing-routing` | PASS | 457 s | - | - |
| `t1:emcon` | PASS | 221 s | - | - |
| `t1:frontend` | PASS | 36 s | - | - |
| `t1:lqa` | PASS | 247 s | - | - |
| `t1:idle-cpu` | PASS | 44 s | - | - |
| `t0:unit-tests` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `t0:stub-e2e` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `unit:radio` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `unit:controller-layers` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `unit:harness` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `unit:kiosk` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `unit:5066` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `unit:core-services` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `t1:appa-tx` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `t1:wid0-poor` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `t1:110d-channel` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `t1:power` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |
| `t1:tuner` | run by the second worker, see `verify/cloud-combined2-1223` | - | - | - |

`t1:110d-full` is not run here, on the coordinator's instruction: the full MIL-STD-188-110 conformance pass on the x86 cluster covers this modem code, 182 of 182 results at pin 62 (mARScom-modem issue #2), merged to main as `60b761e`.

## Findings

### `unit:rx`: the two changes in `tools/gale_rx.py` work together here

All 19 test files of the case ran. 18 exited 0. The only failure is the known one in `tests/test_gale_rx_recorder.py` (39 of 40 passed). `tests/test_gale_rx.py`, which holds the tests of both merged changes (`MoverHold` for the recordings mover, station#14, and `WwvHold` for the WWV freeze and thaw, station#41), exited 0.

### `third_party/m110-modem` is byte-identical to Modem `60b761e`

Checked by Git blob ID and file mode, assembled station tree `4d5ad669` against mARScom-modem `60b761e`.

| Directory | Files in the child | Identical | Different | Missing | Only in the assembled tree |
|---|---|---|---|---|---|
| `third_party/m110-modem` | 867 | 867 | 0 | 0 | 3 |
| `third_party/m110b-appc` | 44 | 26 | 10 | 8 | 0 |

- No `m110-modem` file differs. The three extra files come from the frozen base, in `third_party/m110-modem/excluded_from_git/final review/`: `CODE_REVIEW_SUMMARY.md`, `CRITICAL_PATCH_D1D2_FIX.md` and `mode_detector_FIXED.h`.
- The Appendix C directory is not identical, for the reason given under "Not in this candidate". The 182 of 182 result is for the modem at `60b761e`. It therefore covers the `m110-modem` code in this candidate, but not its older Appendix C receiver.
- The 182 of 182 figure is from the coordinator and the title of merge `60b761e`. This session did not read issue #2 or rerun the cluster pass.

### `t1:aqc`: the known second-pass failure

The first AQC pass was good in all three phases, follow-on channel both ways included. Only the two follow-on phases of the second pass failed, first `B calls A`, then `A calls B`, as on base. All other phases of the call passed. PR #29 gives the cause: the `--aqc` path in `tools/agent_walk.py` runs the AQC phase twice in one run directory.

### `t1:payload-modes`: the payload check passed

The only failed phase is `T1 station tables`, which needs station access. The phase the case is named for, `T1 payload modes`, passed in 58.2 s. The call also ran and passed the phases `Appendix A transmit`, `110D WID 0 on ITU Poor`, `110D channel measurement`, `T1 power primitive` and `T1 tuner primitive` on this candidate's modem. No station was connected to: both names failed to resolve.

## Conclusion

Of the 11 cases run here, 8 passed and 3 failed. Each failure is exactly a known base failure, so nothing was rerun. No failure here comes from the merges of 2026-12-23. Times are close to base. The largest difference is `t1:stand`, 1116 s against 1018 s.

This says nothing about the Modem Appendix C changes, which are not in the candidate, or about the 13 cases of the second worker.

## Not tested

- The Modem Appendix C changes, and the new tests left out of the map.
- `t1:station-tables` and `t1:110d-full`, by instruction.
- Any hardware or on-air path. MELPe was not present.
