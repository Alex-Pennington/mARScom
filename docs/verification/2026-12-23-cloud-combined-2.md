# Cloud run for cand/1223-all, second half, 2026-12-23

Verification only. No product code, test, limit, pin or candidate was changed. No radio, station or on-air test was involved.

**Status: COMPLETE, 13 of 13 cases finished: 11 passed on the first run, 1 passed on its rerun, and 1 failed with exactly the known base failure.**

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

The setup is the one in the report of PR #29, script unchanged, with `openssh-client` also installed. The Python module `cloudinit` was added after `unit:core-services`, see `unit:kiosk` under Findings. The real systemd runs in its own namespaces. The station names do not resolve on this machine, and no station was connected to.

## Results

Cases run one at a time through `suite-harness.sh <dir> run <case>`, each with its own log, in the order of the table. Port 4101 was checked free before each case. Time is the wall time of the whole harness call.

| Case | Result | Time | Rerun | First error |
|---|---|---|---|---|
| `unit:radio` | **FAIL** | 228 s | no, known | `test_week_rollover` in `tests/test_slot_boundaries.py:27`: the code returns the real path, the test expects its `/proc/<pid>/fd` alias. Same as base. |
| `unit:controller-layers` | PASS | 13 s | - | - |
| `unit:harness` | PASS | 94 s | - | - |
| `unit:kiosk` | **FAIL** | 26 s | PASS, 25 s | `test_cloud_init_takes_it_as_a_vendor_shell_script` in `tests/test_tester_card.py:352`: `ModuleNotFoundError: No module named 'cloudinit'` |
| `unit:core-services` | PASS | 295 s | - | - |
| `unit:5066` | PASS | 969 s | - | - |
| `t0:unit-tests` | PASS | 109 s | - | - |
| `t0:stub-e2e` | PASS | 302 s | - | - |
| `t1:appa-tx` | PASS | 107 s | - | - |
| `t1:wid0-poor` | PASS | 11 s | - | - |
| `t1:110d-channel` | PASS | 25 s | - | - |
| `t1:power` | PASS | 4 s | - | - |
| `t1:tuner` | PASS | 0 s | - | - |

## Findings

### Compared with base

No new failure came from a merge. Of the 12 cases that also ran on `cand/1222-base` (PR #29), all 12 gave the same result here: 11 PASS, and `unit:radio` with the same failure. `unit:kiosk` has no base result.

`t1:appa-tx` took 107 s here and 26 s on base. It was the first T1 case on this machine and built the modem first, which ended about 71 s after its start. On base, other T1 cases ran before it.

`unit:core-services` took 295 s here and 179 s on base. The harness gives 171 s for the target itself. The other time was not examined.

### `unit:radio`: exactly the known base failure

All 19 test files of the case ran, and the harness names every file that fails. Only `tests/test_slot_boundaries.py` did, with one of its two tests: `test_week_rollover`, line 27. The returned tuple and the expected tuple differ only in the directory: `/home/user/w/s/station/.t/tmp/...` against the harness alias `/proc/229/fd/3/...` of the same directory. The slot and the time are equal. PR #29 explains the cause: a mismatch between a test and the harness, not the machine and not a merge. Not rerun, by instruction.

### `unit:kiosk`: the machine, not a test and not a merge

The first run failed in one of the 8 test files. `tests/test_tester_card.py` ran 97 tests with one error: `test_cloud_init_takes_it_as_a_vendor_shell_script` imports `cloudinit`, and this image does not have that Python module. The test file is byte-identical on `cand/1222-base`, so no merge brought this in.

For the rerun, on the coordinator's instruction and between two cases, the `cloudinit` module was made importable. Only the module directory was copied out of the Ubuntu package `cloud-init` 26.2-0ubuntu1~24.04.3, and its Python library dependencies were installed. The package itself was not installed: there is no cloud-init unit file on the machine, and no cloud-init service was enabled or run. The queue was held while this was done, and no running case was disturbed.

The rerun passed. Nothing still failed, so the case was not run on `cand/1222-base`. Its base result is therefore still unknown.

| Test file | First run | Rerun | Tests in the rerun |
|---|---|---|---|
| `tests/test_kiosk_walk.py` | PASS | PASS | 32 |
| `tests/test_ui_sheet.py` | PASS | PASS | 32 |
| `tests/test_ui_untag.py` | PASS | PASS | 4 |
| `tests/test_eng_direct.py` | PASS | PASS | 122 |
| `tests/test_eng_gates.py` | PASS | PASS | 39 |
| `tests/test_eng_takeover.py` | PASS | PASS | 62 |
| `tests/test_tester_card.py` | **FAIL**, 1 error in 97 | PASS | 97 |
| `tests/test_install_gale_kiosk.py` | PASS | PASS | 2 |

No test was skipped in the rerun.

The e11 tests in `tests/test_eng_direct.py` (class `E11`, Station PR #59) all passed. The file prints dots and not test names, so this is read from its result: 122 tests run, no failure, no skip.

| e11 test | On `cand/1222-base` | Result |
|---|---|---|
| `test_e11_decodes_with_the_m110a_rx_of_the_station_s_layout` | absent, new here | PASS |
| `test_e11_refuses_before_any_key_when_neither_layout_has_m110a_rx` | absent, new here | PASS |
| `test_a_mode_passes_only_on_the_payload_sent` | present | PASS |
| `test_eom_alone_or_nothing_decoded_does_not_pass` | present | PASS |
| `test_the_decoder_runs_with_its_temp_files_in_the_job_scratch` | present | PASS |
| `test_quality_text` | present | PASS |

The setup in PR #29 does not name this module, because the case was not run there. A worker that runs `unit:kiosk` needs it.

## Not tested

- `t1:110d-full` and `t1:station-tables`, by instruction.
- Every case of PR #30.
- Any hardware, any on-air path, MELPe.
