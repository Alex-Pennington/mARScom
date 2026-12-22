# Roadmap 1222-A · offline code fixes

Track A of [ROADMAP-CURRENT](ROADMAP-CURRENT.md). None of these needs a station: each is a code fix with a test, done by a pool worker in its own worktree, merged on its child's main. When all ten are merged and the pins move in `station-pins.txt`, gate **G1** opens the next station release (R1).

| Order | Issue | Priority | Repo | Done when | Unblocks | Status |
|---:|---|---|---|---|---|---|
| A1 | [Station #41](https://github.com/Alex-Pennington/mARScom-station/issues/41): decode transient stays frozen after a WWV block | P1 | station | The cause is found. A decode frozen for a WWV block is always thawed when the block ends, even when gale-rx or the scanner restarts mid-block. A test covers the restart case. | Live recorded decode on both stations | **Branch fix/41-wwv-thaw ebce1a3 landed via pool. Both thaw bugs fixed, root cause unconfirmed. Awaiting T0/T1 (cand/1222-a1).** |
| A2 | [Station #37](https://github.com/Alex-Pennington/mARScom-station/issues/37): capture frames in every leg and record each gap as an event | P2 | station | Frame tap and recorder write gap and start/stop events | Station #30 (arecord gaps, P1) and T6 #36, #38, #39, #40 | **Branch fix/37-capture-gaps 80da0c2 landed via pool. Merge needs the 5 index map lines (cand/1222-a2). Awaiting T0/T1.** |
| A3 | [Station #14](https://github.com/Alex-Pennington/mARScom-station/issues/14): recordings mover in the live cgroup | P1 | station | The mover runs in its own unit by default, not only when `GALE_RX_BACKGROUND_UNITS=yes` | Bench timing for Station #24 and #25 | **Draft PR #51, fix/14-mover-unit 50d4591. t0:deploy-station-tests and untrusted-burst PASS on cand/1222-a3. Awaiting T0/T1 and bench nr_throttled.** |
| A4 | [Network #4](https://github.com/Alex-Pennington/mARScom-network/issues/4): SIS decode records no sender | P1 | network | `sis_in` carries the indication's source node into the decode record, with a test | Web #11 (live check) | **Branch fix/4-sis-sender 1caef80 landed via pool. Core compiles with fix; ctest 4/4. Awaiting T0/T1 (cand/1222-a4).** |
| A5 | [Apps #4](https://github.com/Alex-Pennington/mARScom-apps/issues/4): missing c2dec fails voice silently | P1 | apps (+ station copy of gale_voice.py) | The operator sees why a received 700C clip can't be played, with an acceptance check | | Open |
| A6 | [Web #7](https://github.com/Alex-Pennington/mARScom-web/issues/7): transmit gate can be set but not cleared | P1 | web | Steps screen offers the `dummy_load_clear` step, with a UI test | | Open |
| A7 | [Apps #16](https://github.com/Alex-Pennington/mARScom-apps/issues/16): amateur.json copies drift | P1 | apps, network | Apps and Network copies match greybeard 76d5c2b9, and a test catches future drift | Safer service-table changes | Open |
| A8 | [Network #1](https://github.com/Alex-Pennington/mARScom-network/issues/1): short-address receipts | P1 | network | Unit test: a receipt matches for both the short and the further address of one station | Closes Network #1 | Open |
| A9 | [Station #42](https://github.com/Alex-Pennington/mARScom-station/issues/42): engineering choices assume Gangleri's binary layout | P2 | station | Every engineering choice resolves modem binaries per station, as `modem_bin()` does for e17 | Har's engineering runs in the bench queue | Open |
| A10 | [Station #35](https://github.com/Alex-Pennington/mARScom-station/issues/35): docs cited but missing | P2 | station | docs/test-procedure.md restored from 32e50cd and reviewed. docs/t6-video.md written. | Audit #9 on the bench (needs the procedure) | Open |

T0/T1 for all four run in one pool worker, marscom-t0t1-1222, against candidate index branches cand/1222-base and cand/1222-a1…a4 on Saga. Each candidate pins its fix code; the fix branches moved after that only in PROGRESS.md. At most two pool workers run at a time (Alex, 2026-12-22).

## Rules for each worker

- One issue per worker, one PR per issue, in the owning child repo. The worker opens the PR; merging is on Alex's word.
- Tests for the fix must pass, and the worker reports the commands and output.
- No station, radio, CAT, PTT, serial or audio device access.
- Build and run under the worktree. TMPDIR goes there, never in /tmp.
