# Progress

## 2026-12-22

Session: pool job web-marscom-main-1222-7008 (status review, read-only).

**What changed.** Add this `PROGRESS.md`. No code or index changes. Review the project status
from the index (README, PHASE51, PI-MODEM, STATIONS, PRIORITIES) and the live trackers
(mARScom issues, mARScom-network#6, mARScom-modem#2 roadmap and #32).

**Verified.**
- `python3 check-issues.py`: exit 0. All 93 inherited issues (P0 7, P1 36, P2 35, P3 15) match the register.

**Findings.**
- The README and the `PHASE47`–`PHASE51` headlines say Network #6 "remains open". It was closed
  2026-12-20 on the original ACP127-O inbox criterion (128/128 batch p95 checks passed). Broader
  release qualification still reports FAIL on status and ACK, and priority P is checked separately.
  The README headline is stale.

**Next.**
- 110 conformance (mARScom-modem#2): the M3 full-length pass is queued on pin `integration/full-110-61`
  (1,436 tasks, about 123 compute hours). M4/M5 stage-8 on-air hours and the M6 summary (mARScom#18) follow.
- Receive-chain audit (mARScom#10) and its proposed P0 children #11–#14; P1 #15, #16.
- Suite sync before stations move (mARScom#1); e17 on-air test (mARScom#3).
- Modem #32 (x86 vs ARM64 repeatability) stays open; records stay x86.
- Refresh the README Network #6 line to reflect the closure.

## 2026-12-22

Session: pool job marscom-rehearse-sis (worker).

**Changed:** nothing in the release. This entry records a test run for mARScom-audit issue 8.

**Verified:** `test_rehearse_sis.py` passes 6 of 6 on the assembled suite, with no skips. This includes test_2 and test_4, whose confirm dialog reports `"id": False` as asserted. Exit status 0, 22.4 s. The real core, controller and gale-key ran against the fake radio and PTT line.

Inputs:

- assembled station `cb41ec7656a91134225d42baf49a77d37c6068c6`
- assembled core `d515438f4d93c27f4118887d6ce7bd8d2c626d80`
- mARScom-station `eba03e7939d728743445ab71b3e2110d23060ec0`
- mARScom-audit `673f48a826bb6ffe56b5b4e55ecbc55b6d737f58`

Commands, with `W` a scratch directory, `TMPDIR=$W/t` and `GALE_REHEARSE_BUILD=$W/build`:

```sh
bash prepare-suite.sh $W/suite $W/bases/greybeard-ale-public $W/bases/phoenix_nest_mars
cd $W/suite/station
GALE_JOBS=2 nice -n 19 bash scripts/rehearse_sis.sh --core-repo ../station-core/P --core-ref marscom-release --build-only
GALE_REHEARSE_CORE=$W/build/appliance-core GALE_M110A_TX_FILE=$W/build/m110a_tx_file python3 -I tests/test_rehearse_sis.py -v
```

`systemctl --user list-units --all 'gale-rehearse*'` lists no unit after the run.

**Next:** the session that triages the audit issues decides whether to close mARScom-audit issue 8. No follow-ups filed.

## 2026-12-22

Session: marscom-candidates-1222 (pool job, dispatched by tyr-marscom-audit-1222-e3d7).

### What changed

Build five suite verification candidates, not releases, each pushed to Saga as its own branch off main:

- `cand/1222-base` pins every child at its main. It maps the new station docs `docs/bigbrain.md`, `docs/receiver-inventory.md` and `docs/receiver-replay.md`. It also maps `docs/station-controller.md` and `docs/rx-scheduler.md`, which station fixes edit and which the map previously left to the frozen base copy.
- `cand/1222-a1` is base with Station a4b5be3 (station#41).
- `cand/1222-a2` is base with Station 0a1c0af (station#37), plus the map lines for its five new files.
- `cand/1222-a3` is base with Station bad1e8d (station#14).
- `cand/1222-a4` is base with Network a0f973e (network#4). Only the core moves.

Each branch changes `station-pins.txt` and regenerates `station-candidate.json`; base and a2 also change `station-files.txt`. The assembly epoch in `station-tree.py` stays unchanged and no check changes.

Six files on the child mains stay unmapped because station main's `tools/harness_targets.json` has no entry for them. Mapping them fails `harness.py check-path-map` with `unmapped: <path>`. The files are station `tests/test_bigbrain.py`, `tests/test_m110d_stream.py` and `tools/bigbrain.py`; link `tests/ale_rx_timing_test.py`; and modem `tests/test_air.py` and `tools/air.py`. Leaving them out was the coordinator's ruling, and the coordinator files the station issue.

### Verified

- `bash prepare-suite.sh <fresh dir> <greybeard clone at 76d5c2b9> <phoenix clone at f1e2d40>` ran twice per branch, each time in a fresh directory. All ten runs exited 0, printing `Offline source match` (check-candidate.py) and `PASS paired release, seven negative cases and deployment bundle heads` (test-candidate.py). Both runs of each branch produced the same station and core IDs:

| Branch | Station | Core |
|---|---|---|
| base | fb3765b14a89428b1ee71445b4087a024f51d0e2 | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a1 | c99a13289124218ba6200f84ab6c6274116d2f4b | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a2 | 63300ec1f07ec23752ba05fd2e0babb315cb7331 | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a3 | 79f5b62adfb49d5c28d36685de6e16ebdf270dab | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a4 | fb3765b14a89428b1ee71445b4087a024f51d0e2 | 7c709d96ef1cfc4c995f48c1970ff0a0f60102fa |

- At wrap time, each branch's receipt digests were checked against its `station-pins.txt` and `station-files.txt` (sha256 of `git show <branch>:<file>`). All five match, exit 0.

### Next

- The four fix workers verify their fixes against these candidates and run the harness themselves.
- The six unmapped files need `harness_targets.json` entries on station main. The coordinator files that issue in mARScom-station.

## 2026-12-24 — tyr-lead-ale-public-orchestrator-1224-1532 (off-line decode)

Scope: the off-line decode work handed off by `tyr-lead-ale-public-orchestrator-1224-0227`. Read-only in mARScom-station 3a54d0f, mARScom-modem de37fd2, mARScom-link 1d8ad13 and greybeard-ale 087c7765. No file in any repo changed. The 99-hour test (radioberry) was not touched.

### What changed

- Define the real-time / off-line split from the code. Each modem has one decoder core used by both paths: 110A `ModemRX`, 110D `AppDRx`, Appendix C `decode_baseband`, ALE `Codec/ale_decoder.h`. Real time runs `m110_lan --rx-in - --rx-fast`, `m110d_rx --stream -v`, `appc_rx --stream-48k` and ale-scan/ale-engine. Off-line runs `m110a_rx` whole-message decode with chain voting and an offset search, `m110d_rx --stream --phase-retry`, `appc_rx` on the file, and `ale-rx` hard and soft, all from `gale_rx._decode`.
- Evaluate the benefit on munin's 4,934 current Gangleri listings (2026-11-26 to 12-22), paired on waveform and SHA-256. 110A: 3,745 decoded by both paths, 5 off-line only, 7 same-burst disagreements, 11 live only; every success at offset 0. Appendix C: 87 decoded by both, 0 off-line only. 110D: 111 off-line only, all in windows with no live event at all; live has never decoded WID 10-12. None verified: the deployed worker had no content check. The worker's live pairing matches on the mode label, which differs between the paths.
- Alex ruled, in the question dialog: drop off-line decode.
- munin: stop and disable `gale-recorded-decode@gangleri.timer` (user unit). Code and unit files kept.
- Gangleri: `gale-rx.conf` sets `decode = no` and `recorded-decode-worker = no`; backup `gale-rx.conf.before-drop-offline-1224` beside it. gale-rx there was already inactive and disabled.
- Har: no gale-rx unit, config or decoder process (checked through Saga). Nothing changed. munin now holds Har's host key (same key Saga sees for har.local); munin's own key is not authorised on Har.
- Alex states no station runs today; the machines are in other use.

### Verified

- `systemctl --user is-enabled gale-recorded-decode@gangleri.timer` prints `disabled`; `is-active` prints `inactive`; `pgrep -af recorded_decode` finds no process.
- On Gangleri, `grep -n -E "^(decode|recorded-decode-worker) " gale-rx.conf` prints `18:recorded-decode-worker = no` and `20:decode = no`.
- Findings checked by separate review agents against the source and the listings.
- Token figures: not recorded. `~/claude-doctor/tools/weekly-tokens.py` is absent on munin (`No such file or directory`).

### Sessions started

None. Only in-process subagents (survey and review readers), all finished.

### Next

- mARScom-contracts: `tyr-nodemap-marscom-contracts-orchestrator-1224-0952` holds the ruling and updates `offline/recording-decode.md`. No reply at wrap time.
- No issues filed: the ruling drops the off-line path, so its defects (mode-label pairing, missing content check, stale deploy) need no fix.
