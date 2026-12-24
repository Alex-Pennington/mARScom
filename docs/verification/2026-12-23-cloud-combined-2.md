# Cloud run for cand/1223-all, second half, 2026-12-23

Verification only. No product code, test, limit, pin or candidate was changed. No radio, station or on-air test was involved.

**Status: IN PROGRESS, 4 of 13 cases finished. "Queued", "running" and "pending" are not results.**

The first half (`unit:rx` and the `t1` cases up to `t1:idle-cpu`) runs on another machine, see PR #30.

## Inputs

| Item | Value |
|---|---|
| Candidate | `cand/1223-all` at `4dca27d` (a test candidate, never a release) |
| Station ID | `4d5ad669e121db2fc4959a2da0fe7b125602f85a`, tree `6c35d6adb2bd24af321a5595d8c744f49e49148a` |
| Core ID | `874ccc99bce3177d945bd643dd570c7ddcdc1161`, tree `666be59e3c5f7e7b6fb8d5d47b80a3cf1216f32e` |
| Station base | greybeard-ale-public `76d5c2b940365713f88582571730d332f2f2e8e6` |
| Core base | phoenix_nest_mars `f1e2d4024907cf46389875acc77d6846b5e70cc2` |
| Compared with | PR #29, `cand/1222-base` at `accd1f2` |

`prepare-suite.sh` exited 0 and printed `Offline source match 4d5ad669... 50a6129d...` and `PASS paired release, seven negative cases and deployment bundle heads`. **The station and core IDs match those in PR #30.** The pins and the lines in `station-files.txt` are listed there and not repeated here. Its limits apply here too: the Modem Appendix C receiver changes are not in this candidate.

## Machine

Cloud VM, 4 CPUs (Intel Xeon, 2.10 GHz), 16087 MiB RAM, no swap. Ubuntu 24.04.5, kernel 6.18.44. Python 3.12.3, NumPy 1.26.4, SciPy 1.11.4, pyserial 3.5, Node 22.24.0, Chromium headless shell 159.0.8154.112. PRs #29 and #30 report the same machine with a 2.30 GHz CPU, so times are not exactly comparable.

The setup is the one in the report of PR #29, script unchanged, with `openssh-client` also installed. The real systemd runs in its own namespaces. The station names do not resolve on this machine, and no station was connected to.

## Results

Cases run one at a time through `suite-harness.sh <dir> run <case>`, each with its own log, in the order of the table. Port 4101 was checked free before each case. Time is the wall time of the whole harness call.

| Case | Result | Time | Rerun | First error |
|---|---|---|---|---|
| `unit:radio` | **FAIL** | 228 s | no, known | `test_week_rollover` in `tests/test_slot_boundaries.py:27`: the code returns the real path, the test expects its `/proc/<pid>/fd` alias. Same as base. |
| `unit:controller-layers` | PASS | 13 s | - | - |
| `unit:harness` | PASS | 94 s | - | - |
| `unit:kiosk` | **FAIL** | 26 s | pending | `test_cloud_init_takes_it_as_a_vendor_shell_script` in `tests/test_tester_card.py:352`: `ModuleNotFoundError: No module named 'cloudinit'` |
| `unit:core-services` | running | - | - | - |
| `unit:5066` | queued | - | - | - |
| `t0:unit-tests` | queued | - | - | - |
| `t0:stub-e2e` | queued | - | - | - |
| `t1:appa-tx` | queued | - | - | - |
| `t1:wid0-poor` | queued | - | - | - |
| `t1:110d-channel` | queued | - | - | - |
| `t1:power` | queued | - | - | - |
| `t1:tuner` | queued | - | - | - |

## Findings

### `unit:radio`: exactly the known base failure

All 19 test files of the case ran, and the harness names every file that fails. Only `tests/test_slot_boundaries.py` did, with one of its two tests: `test_week_rollover`, line 27. The returned tuple and the expected tuple differ only in the directory: `/home/user/w/s/station/.t/tmp/...` against the harness alias `/proc/229/fd/3/...` of the same directory. The slot and the time are equal. PR #29 explains the cause: a mismatch between a test and the harness, not the machine and not a merge. Not rerun, by instruction.

## Not tested

- `t1:110d-full` and `t1:station-tables`, by instruction.
- Every case of PR #30.
- Any hardware, any on-air path, MELPe.
