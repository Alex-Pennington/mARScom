# Handoff · tyr-marscom-audit-1222-e3d7 → successor · 2026-12-23

Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md` first. It is not copied here.

## 1. Task as launched

Pool job `marscom-audit-1222-e3d7` in its own clone of mARScom (the suite index) at `/home/rayven/.local/state/ccd/pool-jobs/marscom-audit-1222-e3d7/mARScom`. Branch `pool/marscom-audit-1222-e3d7`, origin `saga:/opt/repos/mARScom.git`. Alex's opening ask: *"look at the roadmap and progress of this repo and all of it child repos. report open issues, status in the roadmap, next steps"*.

The job then grew, in order:
1. A one-card-at-a-time triage of every open issue across the index and its 8 children.
2. A new roadmap.
3. Track A of that roadmap (offline fixes), run through pool workers.

Standing launch constraints:
- Own only this workspace.
- Never push to main or master, never force-push, never merge.
- Commit and push after each piece of work: `git push origin HEAD:pool/marscom-audit-1222-e3d7`.
- A guard block or permission denial means ask Alex.
- Keep dev binaries out of /tmp, /var/tmp and /dev/shm.
- Never touch /opt/odin.
- Never reboot Farm1.
- The job stays open until Alex says it is finished. Only then:
  1. run /wrap, then commit and push what it writes;
  2. run `bash ~/cc-dispatch-work/scripts/ccd_own.sh pool-finish --job marscom-audit-1222-e3d7`;
  3. read pool-finish's list before ever adding `--ack-discard`.

## 2. Done and merged

Nothing was merged to any `main`. Pushed to `origin/pool/marscom-audit-1222-e3d7` (tip `5f60aa5`):
- `ae10772` Network #6 closure wording in the README and PHASE51.
- `c1bd575` coordination links repointed to mARScom #20.
- `cd3498b` the stop of the latency track.
- `a72cc4e` TRIAGE-2026-12-22.md.
- `4ad2261` and `6b16d9e` ROADMAP-CURRENT.md, plus ROADMAP-1222-A.md (Track A).
- `2e172a3` and `5f60aa5` Track A status updates.

GitHub triage (done):
- 139 → 107 open issues across 9 repos. The details are in TRIAGE-2026-12-22.md.
- Filed station #52 (six child-main files lack harness_targets entries) and #55 (T0 `service names`: tools/eng_direct.py names 3 services). Both P2.
- Commented station #41 with the worker's findings.

## 3. Open, and where

Track A, ROADMAP-1222-A.md. A1–A4 are pushed and pool-finished. Pool-land opened these PRs, all unmerged:

| Item | PR | Branch / head | Verified so far |
|---|---|---|---|
| A1 station#41 | station **#53** | fix/41-wwv-thaw ebce1a3 | Two thaw bugs fixed. The root cause of the 18-minute freeze is unconfirmed (needs Har's 2026-12-19 journal; not read). |
| A2 station#37 | station **#54** | fix/37-capture-gaps 80da0c2 | Merge also needs the 5 index map lines from cand/1222-a2. |
| A3 station#14 | station **#51** (draft) | fix/14-mover-unit 50d4591 | t0:deploy-station-tests and untrusted-burst PASS. |
| A4 network#4 | network **#8** | fix/4-sis-sender 1caef80 | Network ctest 4/4. The real core compiles with the fix. |

Verification candidates: index branches on Saga, not releases. Each pins its fix's code; the fix branches moved after the pins only in PROGRESS.md.
- `cand/1222-base` accd1f2: every child at main, with Apps 3b048e5.
- `cand/1222-a1` 19dda4f, `-a2` 0c30cc2, `-a3` 50fa73c, `-a4` 2c21709.

T0/T1/unit verification run by worker `marscom-t0t1-1222` (munin). Logs are in `/home/rayven/.local/state/ccd/pool-jobs/marscom-t0t1-1222/mARScom/work/run2-*.log`.
- **Base:** units PASS except unit:radio (`test_slot_boundaries` `Schedule.test_week_rollover`, a pre-existing failure). t1 PASS: appa-tx, wid0-poor, 110d-channel, 110d-full, power, tuner.
- **Base, invalid failures:** every stand case FAILED in 0 s: stand, aqc, groundzero, payload-modes, wwv-clock, standing-routing, emcon, frontend, lqa, idle-cpu. Cause: **127.0.0.1:4101 on munin is held by an SSH port forward** (sshd session 68067 from 10.77.77.2, open since 2026-12-22 17:42). It isn't ours. Alex has not ruled on it; see section 6.
- **Base, workspace failures:** t0 unit-tests (vitest tuner) and stub-e2e (playwright tuner) fail with "socket path too long for AF_UNIX". The worker's clone path is 65 bytes and e2e/tuner-sim.ts hard-codes `<repo>/.tmp`. This is a test bug; no issue filed yet.
- **a1:** identical to base so far (units, appa-tx, wid0-poor, 110d-channel). It was in 110d-full at the last look. a2–a4 have not run.

Not started: A5–A10 in ROADMAP-1222-A.md.

Blocked:
- Station #41's root cause needs Har's journal.
- Every T1 stand case needs port 4101 freed.

## 4. Live sessions this session started

- `marscom-t0t1-1222` (bg, munin, pool job f514cce3, branch verify/t0t1-1222). Runs the T0/T1/unit rerun on cand/1222-base, then a1–a4 one at a time, with the 110d full matrix on all five (Alex's ruling). Now on a1. Its brief asks for one report at the end; check its logs after each candidate. Don't wait for that report.

All other workers this session started have run pool-finish: station-41-wwv-thaw, station-37-capture-gaps, station-14-mover-unit, network-4-sis-sender, marscom-candidates-1222, and the earlier marscom-rehearse-sis.

## 5. Peer sessions on the same problem

- `tyr-lead-ale-public-orchestrator-1222-1119` is the modem#2 lead and bench lead. Alex: its scope is "modem#2 only". It plans to land integration/full-110-61 (or its successor) on modem main as one `--no-ff` PR carrying modem #41 and #52, on Alex's go. It has the station bench-only issues #1, #2, #3, #13, #20, #24, #25. No fix landed from it in this window that this session tracked.
- `tyr-93` is the window Tyr. It is not the bench lead, and it took no action.

## 6. Alex's rulings in this task

Settled; don't ask again.

Triage, all applied:
- mARScom #1: close it and open a new thread (#20).
- #11–#16: apply as proposed.
- Modem #41/#52: tell tyr-lead. tyr-lead keeps leading the modem line.
- Station P1s: code-check them and apply all.
- Apps #5: move to Station (now station #50), keep open.
- Apps #4: keep P1.
- Network #1: keep it open for the test.
- Network #2 and #3: P2.
- Network #6: stop the latency track and note it. The misses were review flags, not faults.
- Contracts: apply.
- Audit #8: run the test on a pool worker (6/6 passed, closed).
- Gangleri placement for that worker: "Keep on Gangleri".
- Web: apply.
- Priorities: apply.
- P2/P3 sweep: close 16 and comment 38; close the dupes, keep the ideas at P3.

Process:
- Worktree for index edits after the guard block: "Use a worktree".
- Rename the roadmap to ROADMAP-CURRENT, split Track A into ROADMAP-1222-A, and start pool workers on it: "dispatch your own worker on the a series".
- "You're a tyr": coordinate, don't run tests yourself.
- Verify through the suite test harness, not hand-run test files: "read the repo docs!" "the test must be run".
- PRs open through **pool landing** (worker pool-finish, then pool-land on Saga), not by hand.
- T0/T1 need no radio; the stand stations are built from source, fresh. Use the pool to dispatch a worker to run them.
- **Run at most 2 pool workers at a time.** "Wrap up your agents."
- Station #41 isn't tyr-lead's ("No, modem#2 only").
- Run t1:110d-full on all five candidates.
- Don't read Har's host key or add it to munin ("Why do you need hard keys on munin"). Leave t1:station-tables out.
- Last words, 2026-12-23: "stop and report only", "dont do anything". **Hold the T0/T1 worker as it is, and send it nothing, until Alex says otherwise.** Port 4101 has no ruling.

## 7. First steps

1. Reply to `tyr-marscom-audit-1222-e3d7` with `ack docs/briefs/2026-12-23-tyr-marscom-audit-1222-e3d7-handoff.md` and your first step.
2. Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md`.
3. Confirm `marscom-t0t1-1222` is reporting to you: it gets a redirect message after your ack.
4. Do nothing else until Alex speaks; his last ruling was "stop and report only". When he does, the open decision is port 4101 (section 3). Put it to him in AskUserQuestion with the facts above.
5. Watch the T0/T1 logs yourself, after each candidate.
