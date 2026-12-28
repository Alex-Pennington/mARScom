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

## 2026-12-24 — tyr-marscom-orchestrator-1223-2050 (work that needs no station)

Scope: finish every open item of the index that needs no station, in all suite repos. The present roadmap is in mARScom #20.

### What changed

- Record of the transmission hours, transmit level of D11S and D12S, simulator repeatability across processors, ALE receiver comparison: merged, issues closed.
- Tuner: the radio controller switches the tuner to the transmit port before each ordered key, and keys nothing without an ok from the tuner (Station PR 66).
- Help pages: keys come from the key sheet; 47 English and 47 STE cards; the reply says which language it served (Contracts PR 9, Apps PR 20, Web PR 16, Tutorials PR 3).
- Remove the classic key layout; a station set to classic starts with the new one (Web PR 17, Station PR 67).
- Radio silence in practice mode: F11 stays practice only, and the screen says that the real station is not silent (Web PRs 18 and 19).
- Index: pin the merged mains of all eight repos; add `station-removed.txt`, the list of base files that no child has any more (PR 39). Point coordination at #20 and record the stop of the latency track (PR 38).
- Offline decode: merged, then parked by Alex. The code stays and is switched off.

### Verified

- Final index tree, 18 hosted jobs, 97 cases: https://github.com/Alex-Pennington/mARScom/actions/runs/51686462572. Compared case by case with runs 51674254627 and 51677599037: no difference. Core `ctest` 76 of 76, station `ctest` 21 of 21.
- Cases that fail before and after: `unit:ale` (Station #69), `unit:radio` (Station #57), `t0:service-names` (Station #55), `t1:payload-modes`, 7 browser pair tests, `qualify_bigbrain`, `summary-page-without-cluster`.
- Web PR 19: 1692 unit and 172 stub end-to-end tests pass, https://github.com/Alex-Pennington/mARScom-web/actions/runs/51680938942.
- `bash -n prepare-suite.sh` exit 0; `python3 -m py_compile station-tree.py check-candidate.py test-candidate.py` exit 0.
- Not tested: any radio, station, real tuner or kiosk.

### Sessions started

- Cloud workers, 2026-12-23 20:55Z to 2026-12-24 04:58Z: 33 session ids appear in this session's log. They did the Track A fixes and the test reports of index PRs 25 to 31 and 33 to 36. Their state was not read again at wrap time. They are listed, and can be stopped, at claude.ai/code.
- In-process subagents from 2026-12-24 on, in the table below: all finished.
- No background session on this machine.

### Tokens

`weekly-tokens.py 2026-12-23T20:51:01Z`, exit 0. This session: 591 requests, 145,945,300 tokens, peak context 366,367, 7 compactions; a second entry of the same name: 22 requests, 3,242,364 tokens, peak 199,381, 0 compactions.

| Subagent | Requests | Tokens | Peak | Compactions |
|---|---|---|---|---|
| Independent review of corrected help pages | 41 | 6,814,101 | 255,431 | 0 |
| Two-worker fault test for decode jobs | 110 | 23,078,706 | 365,523 | 1 |
| Content check for 110D and Appendix C | 90 | 19,088,617 | 361,885 | 1 |
| m110_lan level of D11S and D12S | 39 | 6,042,708 | 224,335 | 0 |
| Correct false statements in help pages | 73 | 16,685,347 | 363,939 | 0 |
| Guide cards text, English and STE | 74 | 15,683,200 | 359,675 | 0 |
| Report page: unbroken hour per mode | 26 | 2,936,693 | 154,897 | 0 |
| Test all new parts together | 104 | 21,173,861 | 365,722 | 1 |
| Tuner transmit port before keying | 116 | 26,513,646 | 365,729 | 1 |
| Contracts guide fields, issue 7 | 24 | 3,435,780 | 202,153 | 0 |
| Port finished help pages to Web | 79 | 13,921,754 | 292,124 | 0 |
| Update the suite index for step 3 | 100 | 23,086,921 | 330,503 | 0 |
| Move the index to the merged versions | 43 | 5,072,986 | 149,449 | 0 |
| Last practice-mode wording fixes | 42 | 5,557,082 | 199,057 | 0 |
| Radio-silence warning in practice mode | 88 | 25,191,258 | 363,165 | 0 |
| Remove the classic screen layout | 126 | 24,089,889 | 362,433 | 1 |
| T6 video builder, Station 36-40 | 23 | 2,740,749 | 159,870 | 0 |
| Web guide keys from the sheet | 42 | 9,340,813 | 311,358 | 0 |
| Apps guide server in two languages | 70 | 14,434,639 | 363,196 | 1 |
| Qualify the common decode profile | 77 | 16,577,206 | 330,517 | 0 |

### Next

- Radio work, on Alex's go: #3, #15, Station #37, and the port change on a real tuner.
- Found and not fixed: Station #68 (fallback channel table has no antenna ports), Station #69 (`test_rlsu_leg`), Apps #21 (docs on the tuner sequence).
- 21 help pages have a title that differs from their screen name; the list is in a comment on Web PR 19.
- Three workspaces stay because the removal guard protects scratch copies in them: `mARScom/.claude/worktrees/pins-6`, `mARScom/.claude/worktrees/proof-5`, `mARScom-web/.claude/worktrees/nostation-5-web`. Their branches are on GitHub.

## 2026-12-25 — tyr-marscom-orchestrator-1223-2050 (three findings and the antenna port)

Scope: the three findings of the entry before, chosen by Alex, and his ruling on the antenna port.

### What changed

- Alex rules in the question dialog, 2026-12-25: "Table decides". Only the station's channel table sets the tuner's antenna ports.
- Radio controller: with no channel table of record the port is 1, and a channel whose old entry names another port is not keyed, with the reason. With `tuner-via-core = yes` the port that the tuner reports must equal the table's port (Station PR 71, closes Station #68).
- Core: ignore a port sent in `channel_put`, with a note; serve the table's port or null; a reload replaces old ports (Network PR 12, Apps PR 23).
- Channel form and CHANNELS screen show the ports, or "not known", and take none (Apps PR 23, Web PR 20). Help cards in English and STE say the same (Tutorials PR 4, Contracts PR 10).
- `test_rlsu_leg` isolates the station files, so it passes where no private station map exists (Station PR 70, closes Station #69). No product change.
- Apps docs describe who runs the tuner sequence (Apps PR 22, closes Apps #21).
- Index: pin the new mains (PR 41).

### Verified

- Final index tree, 18 hosted jobs: https://github.com/Alex-Pennington/mARScom/actions/runs/51714590360. Compared case by case with run 51686462572: only `unit:ale` differs, from fail to pass. Core `ctest` 76 of 76, station `ctest` 21 of 21.
- Cases that still fail, before and after: `unit:radio` (Station #57), `t0:service-names` (Station #55), `t1:payload-modes`, 7 browser pair tests, `qualify_bigbrain`, `summary-page-without-cluster`.
- Station PR 71: https://github.com/Alex-Pennington/mARScom-station/actions/runs/51702817878. The new refusal test fails without the change and passes with it.
- Not tested: any radio, station or real tuner.

### Sessions started

None. In-process subagents only, all finished.

### Tokens

`weekly-tokens.py 2026-12-23T20:51:01Z`, exit 0. Totals of this session since its start: 651 requests, 163,750,571 tokens, peak context 366,367, 7 compactions; 22 requests, 3,242,364 tokens, peak context 199,381, 0 compactions. Subagents that are new or did more work since the entry before (totals since the start):

| Subagent | Requests | Tokens | Peak | Compactions |
|---|---|---|---|---|
| Index: move to the new versions and test | 32 | 3,152,529 | 141,411 | 0 |
| Ten failing ALE tests: cause and fix | 22 | 1,942,572 | 122,067 | 0 |
| Antenna ports in the substitute channel table | 47 | 6,540,477 | 210,910 | 0 |
| Channel form shows the real antenna port | 111 | 19,427,102 | 366,711 | 1 |
| Correct two documents on the tuner | 18 | 1,847,860 | 149,426 | 0 |

### Next

- Radio work: #3, #15, Station #37, and the tuner port change on a real tuner. The stations become available when all primary cluster loads have run (Alex, 2026-12-25). Transmission needs his go each time.
- With `tuner-via-core = yes` (off by default) the core still tells the tuner its receive port after a tune. The transmit port is checked.
- The review record of the two changed help cards holds the author's review only.
- `test_gale_term.py`, `test_a_send_naming_a_private_name_needs_y`, fails in Web's own staged test on main and with the change alike.
- Three workspaces stay because the removal guard protects scratch files or copies in them: `pins-6` and `proof-5` in this repo, and `nostation-5-web` in mARScom-web.

## 2026-12-26 — tyr-marscom-orchestrator-1223-2050 (stations from scratch, first exchange between them)

### What changed

- `scripts/install.sh` in mARScom-station builds a station from a plain computer: core, screen, radio, records, health, time, GPS, SDR receiver, modem programs and live decoders (Station PRs 81, 84 to 89). It runs again without a change to a station in service, and it stops if the transmit state is looser than at the start.
- A radio on a Raspberry Pi is supported, with live decoders on the Pi's sound stream (Station PRs 86, 89).
- Message text goes out as written: no frequency check, and any classification of the list (Alex, 2026-12-25; Apps PRs 25, 26, Web PRs 21 to 23, Network PR 14, Contracts PR 11).
- Index: pins the Station main with all of this, so `install.sh` downloaded alone installs the modem programs, and the receiver when the SDRplay file is given (PRs 44, 45).

### Verified

- Both stations installed with the script at Station `39af8ee`, every stage done, no failed service.
- On the two stations, 5 W into dummy loads, one channel, reception through the air between the dummy loads:
  - 110A 600S in both directions and 110D D3S from Har to Gangleri: every byte correct.
  - ALE call, answer and link in both directions. Answer 1.14 s, limit 1.31 s.
  - Formal message from Har, receipt from Gangleri, shown at the message on Har.
- Index suite: https://github.com/Alex-Pennington/mARScom/actions/runs/51878137935, 18 jobs, the same case results as PR 44's run. New user's path: https://github.com/Alex-Pennington/mARScom/actions/runs/51878137945, 5 of 5.
- Not tested: an antenna, more than 5 W, the tuner in the RF path, 110D and a formal message from Gangleri, 110B App. C on the air, voice.

### Sessions started

None. In-process subagents only, all finished.

### Tokens

`weekly-tokens.py 2026-12-23T20:51:01Z`, exit 0. This session since its start: 1,118 requests, 279,985,544 tokens, peak context 366,829, 12 compactions. 47 subagents.

### Next

- Station #90: the station's own ALE and ARQ link frames are not marked as its own transmission.
- Station #91: two install and health tests are not in the full suite.
- #3, #15 and the bench items in #20. The tuner stays out of the RF path until its RF intrusion problem is solved (Alex, 2026-12-25).

## 2026-12-26 — tyr-marscom-orchestrator-1223-2050 (two gaps closed, every data mode tested)

### What changed

- Station #90 closed: the fault did not exist. Link frames already mark the station's own transmission, through mARScom-link. Six tests now hold it (Station PR 93).
- Station #91 closed: the two install and health tests are in the harness targets and the index map, so the full suite runs them (Station PR 92, index PR 47).

### Verified

- Every data mode, one message each, both directions, 5 W into dummy loads: 65 of 99 exact from Har to Gangleri, 55 of 99 from Gangleri to Har. The fast modes fail. Har's receive passband ends at 2440 Hz and is the likely cause. Table and method in #3.
- Index suite on PR 47's tree: https://github.com/Alex-Pennington/mARScom/actions/runs/51923251319, 18 jobs, the same case results as run 51878137935.
- Not tested: an error rate per mode, the transmit passbands, an antenna, voice.

### Next

- Link #16: stopping ALE link control during a frame may leave the key window open. Not tested.
- #15, Station #37 and the bench items in #20.
- The stations need no new install: only tests changed.

## 2026-12-28 — tyr-marscom-orchestrator-1227-1635 (candidates 4 and 5, handoff)

### What changed

- Candidate 5 is pinned (index PR 91) and installed on Gangleri and Har: the ARS message forms, ARS encryption with the published all-zero key (off in the shipped file), the TX indicator, and the RLSU listen correction (Link #22). `ROADMAP.md` records it (PR 92). Candidate 4 came before it, on 2026-12-27.
- The first-send step reads the message core from the station user's manager (Harness PR 37). This is on Harness main and not in candidate 5.
- The handoff is `docs/briefs/2026-12-28-tyr-marscom-orchestrator-1227-1635-handoff.md`. The successor is `tyr-marscom-orchestrator-1228-1336`. It acknowledged the brief; its first step is its readiness in mailbox issue 67, then the watch and the 15-minute status, then roadmap 2.8.

### Verified

All on tree `64e49a933109be3b596f4789fb7716d607f5834e`, reused receipts:

- `python3 -IB tools/harness.py run t0 --no-table --no-reuse --slot choice6` on Munin: exit 0, 32 pass, 1 skip, 810 s.
- T1 on Saga: exit 0, 3082 s. Setups of Gangleri and Har: exit 0.
- `bash scripts/test-menu.sh 6` (T6) on Gangleri and Har: exit 0, 27 of 27 steps, 4368 s.
- `python3 -I tools/run_record.py verify RUN` for the T0, T1 and T6 runs: exit 0 for each. Receipts are on Saga in `~/.local/share/marscom-proofs/candidate-5-20261228/` and on the NAS.
- `python3 -IB tests/test_first_send_live.py` on Munin for Harness PR 37: 7 pass; 1 of 7 fails with the old file.
- `scripts/test-menu.sh first-send-live --station gangleri`: exit 2, 0 key presses, no message sent. The step is not proven with the repair.
- Not tested: ARS encrypted text on the air, the picture of the TX indicator on a station screen, MELPe voice, the first message after a restart, payload modes other than 600S, 75S, 75L and 1200S.

### Next

- Roadmap 2.8 (module loader), 2.3 (needs the next candidate), 2.9 (#65), 2.10, 2.14. Link #24, Apps #47 and #49, Station #137, Harness #32.

### Sessions and cost

- Session started: `tyr-marscom-orchestrator-1228-1336` (job 27c628a7, Saga, the successor, running; `claude stop 27c628a7`). The launcher refused the first start because the pool on Munin is off. Alex selected Saga. In-process subagents: all finished.
- Tokens (`weekly-tokens.py 2026-12-27T16:35:00`, exit 0): 612 requests, 151,801,733 tokens, peak context 366,551, 4 compactions. Workers (requests, tokens, peak, compactions): RLSU listen 41, 5,401,351, 198,962, 0; message rules with a radio 28, 2,868,090, 140,330, 0; ARS module 151, 30,768,091, 364,155, 1; ARS cipher 148, 30,138,702, 365,310, 1; ARS compose form 110, 23,008,679, 366,880, 1; TX indicator 122, 27,434,502, 366,775, 1; installer download 22, 3,121,445, 182,768, 0.
- Pruned: the worktrees `pins-c4-1227`, `pins-c5-1228` and the harness worktree `first-send-1228`, all merged. The worktree `handoff-1228` stays, because the successor reads the brief there.
