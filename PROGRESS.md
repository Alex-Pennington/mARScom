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

## 2026-12-24

Session: tyr-lead-ale-public-orchestrator-1222-1119 (modem#2 lead, coordinator). Alex stopped it for
working outside its repo. Handed off.

**Changed.** In this repo: the handoff brief `docs/briefs/2026-12-24-tyr-lead-ale-public-orchestrator-1222-1119-handoff.md`
and this entry. The brief lists what landed and what is open in the other repos.

**Successor.** `tyr-lead-ale-public-orchestrator-1224-0227`. It acknowledged the brief. Its first step: ask Alex
which one step comes next, and in which repo.

**Verified.**
- `gh pr view 75 -R Alex-Pennington/mARScom-modem --json state,mergeCommit`: MERGED. The conformance pass on that pin has 182 of 182 results.
- Every other result in the brief says there who measured or reported it.

**Next.** mARScom-modem#2 stays open: the stage-8 on-air hours, and the summary page (#18, with Codex). No new issues
filed. The open faults are in repos outside this session's scope and are in the brief, section 3 B.

**Sessions started, as `ListAgents` shows them.**
- `tyr-lead-ale-public-orchestrator-1224-0227`, b8831b4f: waiting. `claude stop b8831b4f`.
- `tyr-lead-ale-public-orchestrator-1224-0226`, 7fb1dada: started on the pool by the launcher's default, against Alex's ruling. Already stopped, no work done.
- Cloud, running, told twice to stop, not confirmed: `Raspberry Pi 4 test failures` 54785a, `Mars recording-decode x86 job fix` 6001ca. They can only be stopped in the Claude app.
- Cloud, waiting on a human, nothing owed: `MIL-STD-188-110 decoder workload` 1567c0.
- Cloud, idle: `Recording decode tools` c81ab1, and the ten finished sessions in section 4 of the brief.

**Tokens** (`weekly-tokens.py 2026-12-22T11:19`): 493 requests, 111,497,602 tokens, peak context 366,979, 4 compactions.
Eight local helper agents: 346 requests, 52,178,302 tokens, highest peak 256,593, no compactions. Cloud sessions are not in these figures.
