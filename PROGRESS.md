# Progress

## 2026-12-23 · tyr-marscom-audit-1222-e3d7

Session: pool job `marscom-audit-1222-e3d7` (mARScom index audit, triage and Track A), 2026-12-22 to 2026-12-23.

### What changed

- README.md, PHASE51.md: record that Network #6 closed on the ACP127-O inbox criterion only. Record the stop of the latency track: the Phase 33–51 misses were review flags (baseline × 1.25 + 1 ms), and no hard limit was breached.
- README.md, STATIONS.md: point coordination at mARScom #20, the successor to #1.
- TRIAGE-2026-12-22.md: every triage decision across the index and its 8 children. Open issues fell from 139 to 107.
- ROADMAP-CURRENT.md: the next roadmap, with priorities and blocking order. Three tracks meet at the station release R1.
- ROADMAP-1222-A.md: Track A, the ten offline fixes, with status.
- docs/briefs/2026-12-23-tyr-marscom-audit-1222-e3d7-handoff.md: the handoff brief. No successor launched (greybeard-claude-workspace#109).

### Verified

- `git status --short` is empty, exit 0.
- `git ls-remote origin refs/heads/pool/marscom-audit-1222-e3d7` equals `git rev-parse HEAD` before this entry.
- `test -s` passes on TRIAGE-2026-12-22.md, ROADMAP-CURRENT.md, ROADMAP-1222-A.md and the brief. The roadmap cross-links resolve (grep).
- No code changed in this repository, so there is no test to run here. Fix branches were verified in their pool jobs; the results are below.

### Track A state

- Open PRs, pool-landed and not merged: station #53 (A1, station#41), #54 (A2, station#37), #51 (A3, station#14, draft), network #8 (A4, network#4).
- Verification candidates on Saga: cand/1222-base, cand/1222-a1 through a4. A2 also needs that candidate's 5 station-files.txt lines on the index.
- T0/T1/unit run, by worker marscom-t0t1-1222:
  - Base: units pass except unit:radio test_week_rollover. t1 passes appa-tx, wid0-poor, 110d-channel, 110d-full, power and tuner.
  - Every T1 stand case fails in 0 s: munin's 127.0.0.1:4101 is held by an SSH port forward from 10.77.77.2.
  - The t0 tuner checks fail on AF_UNIX path length.
  - a1 so far matches base.

### Next

- Alex rules on port 4101. Then the T1 stand cases rerun for base and a1–a4.
- Finish a1–a4 and compare each against base.
- Fix station #57 (unit:radio test_week_rollover fails on main) and station #58 (tuner tests overflow the AF_UNIX path in deep checkouts).
- Station #41's root cause needs Har's 2026-12-19 journal.
- A5–A10 are not started. Run at most 2 pool workers at a time.
- Filed this session: station #52 (harness_targets coverage), station #55 (eng_direct service names), greybeard-claude-workspace #109 (/handoff from a worktree), station #57, station #58.

### Sessions started

| Session | Job | State | Stop |
|---|---|---|---|
| marscom-rehearse-sis | not recorded | finished (Audit #8, 6/6 pass) | already stopped |
| station-41-wwv-thaw | 518ab9ce | finished, pool-finish 0 | already stopped |
| station-37-capture-gaps | 4f77ac58 | finished, pool-finish 0 | already stopped |
| station-14-mover-unit | 85a57ce6 | finished, pool-finish 0 | already stopped |
| network-4-sis-sender | 3cc772bf | finished, pool-finish recorded | already stopped |
| marscom-candidates-1222 | 404a8c07 | finished, pool-finish 0 | already stopped |
| marscom-t0t1-1222 | f514cce3 | running (a1 of the T0/T1 rerun) | `bash ~/cc-dispatch-work/scripts/ccd_own.sh stop f514cce3` |

### Tokens

`~/claude-doctor/tools/weekly-tokens.py` is missing on munin ("can't open file … No such file or directory"), so no figures are recorded.
