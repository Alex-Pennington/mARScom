# Handoff: tyr-lead, mARScom-modem#2 (MIL-STD-188-110 conformance), 2026-12-22

Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md` in full first. It binds you.

## 1. Task as launched

> Drive mARScom-modem#2 (110 conformance) to done: finish #31/#33/#34/#35, run the final full-length pass on Gangleri, then e17 stage-8 hours and the summary page.

Launch brief: `docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1220-0937-handoff.md`. An interim brief of 2026-12-21 is beside it and is out of date.

You hold the station lock and lead modem#2. The full pass now runs on the x86 cluster, not on Gangleri directly (section 6).

Roadmap: modem#2, comment 7895787737; local source `~/mARScom/mARScom/.claude/roadmap/modem2-roadmap.md`. Its status line is out of date.
- M1 fixes and M2 pin: done for pin 60, and reopened by the failures below.
- M3 full pass: stopped, being split.
- M4 stage 8 ready, M5 one hour per mode on air: after M3.
- M6 summary page, close #2.
- M7 gap lines (#18, #19, #20): separate.

## 2. Done and merged

Nothing of modem#2 is on the modem's `main`. Fixes are merged into immutable pin branches in mARScom-modem:
- `integration/full-110-60` = 5c4f4722a19e0683be2f62ba05fc14476335211d, the current modem pin. It holds #31, #33, #34, #35, #39, #40, #42, #46, #47 and the runner /proc fallback. 58 is withdrawn (not reproducible). Any modem change means a new pin, 61 or later.
- PRs #38, #43, #44, #45, #48, #50, #51 and #53 are open and unmerged on their own bases. Their content is in the pin.
- STANAG check (mARScom#17) and summary page tool (mARScom#18, PR #44): delivered by Codex.

greybeard-pi-cluster: PR #35 (serial limits from address space) is merged and superseded. It is not queued and must not be.

Cluster-side false "scratch exceeded" kills (an exiting process read as hiding its files) are fixed and deployed by the cluster lead.

## 3. Open, and where

**Accepted is not passed.** The cluster accepts a receipt with exit 1; it is a valid conformance failure. Read the verdict inside each record. This session reported early results as clean without doing so, and was wrong.

Results at pin 60, request …8b08f039cc10: 87 of 182 receipts, 81 pass, 6 fail. That request ended on `std::bad_alloc`. Receipts are in `~/greybeard-pi-cluster/local/controller/jobs/1797883088163717664-8b08f039cc10-1/accepted` (read-only). They don't carry into a new request.

| Issue | Row | Path | Result | Fix |
|---|---|---|---|---|
| #54 | 110B-C-3200VL-poor | file | lost at about 21% of 18,000 s, 0 errors before | committed 0242760, not audited |
| #55 | 110B-C-9600VL-doppler-sweep | both | 730 / 1,284 errors, 345 allowed | in progress |
| #56 | 110D-D-wid0L-awgn | file | last 432 bits and EOM missing | 097d37f, diff read, short runs only |
| #34 | 110A-4800Z-2f-2ms-0p5hz | stream | BER 0.14 | in progress |
| #47 | 110A-2400L-2f-2ms-5hz | stream | BER 3.1e-3, 1e-3 allowed | in progress |
| #33, #31 (not yet noted there) | 110A 300L and 150L, 2f-5ms-5hz | stream | 441 s runs: 52,875 of 132,296 and 12,776 of 66,144; 300L file path has 0 | in progress |

Worktrees, under `~/mARScom/mARScom-modem/.claude/worktrees/`. All branches are local, not pushed:
- `appc-fades`, `fix/appc-3200-poor-sweep`: #54, #55. Report: `build/REPORT.md`.
- `wid0-tail`, `fix/m110d-wid0-tail`: #56, worker finished. Its ctest: 15 known failures; `appd_long_poor` and `appd_long_stream` timed out and passed on rerun; `appa_lan_75` failed twice under ctest and passed when run directly on base and fixed. The coordinator's own suite run is still owed.
- `lan-fading-60`, `fix/lan-fading-4800-5hz`: #34, #47, live 300L and 150L. Report: `build/REPORT.md`.

**The split workload:** greybeard-pi-cluster, worktree `~/greybeard-pi-cluster/.claude/worktrees/modem-110-split`, branch `workload/modem-110-full-x86-split`, local. Report: `.scratch/REPORT.md`. Design:
- Basis: 110B and 110D C.6.1, "Each condition shall be measured for at least 60 minutes" (Poor: 5 hours). That is total time, not one transmission. For serial rows the standard states no duration; the hour is the JITC 110B procedure's, as `conformance/tables/README.md` records. The procedure itself was not found on Saga to re-read.
- Serial hour rows 9 x 400 s; App C and D hour rows 3 x 1,200 s (14 whole sweep periods); Poor rows 15 x 1,200 s; 300 s and 600 s rows whole.
- Segment seeds 101 upward; whole rows keep seed 1. The README states this.
- Limits measured at segment length, from VmPeak, because the slot limits address space at `peak_ram_mib` + 256 MiB. Aim for 1,500 MiB or less; live 75L needs more. Timeouts at most 3,600 s, with room for a host half as fast as Saga.
- `combine.py` sums bits and errors per row and gives the row verdict.
- Modem pin and binaries unchanged. The built tree, and the scripts that measured limits, are in `~/greybeard-pi-cluster/.claude/worktrees/modem-110-60/.scratch`. Keep that worktree until the split is merged.

Limits of segments: faults that build up over a long transmission (#54, #56 were such) can go unseen. Alex has been told.

**Owed to others**
- The new split PR goes to `tyr-pi-cluster-saga-1222-0928`, which reviews, pins and queues it. That session agreed: no x86 worker-code change during the run without notice; exit 0 and exit 1 counted separately; whole rows compared with the older receipts; one task that uses up its attempts no longer ends the run.
- A first smoke result from the small hosts (thridi, jafnhar) before long rows go there was requested. Thridi's Python 3.14 failed M110A tasks and it is being reinstalled.
- `conformance/summary_page.py` (PR #44) refuses duplicate rows per path, so M6 needs it to read combined segment verdicts.

**Unresolved**
- File path 110A-2400L-2f-2ms-1hz at 120 s, channel seed 100: 9 errors on two builds (seed 1 passes at 300 s).
- #49 (serial preamble lock depends on the buffer's first sample): open, not needed for #2.
- `~/mARScom/.claude/watch/t6-watch.sh <last comment id>` watches mARScom#1; it is not running. Last id seen: 7900392905.
- Codex on Munin (`codex queue`, thread 01a2981b-cf90-73d0-af1b-9997cc273cf9, host `munin.internal`) holds mARScom#11 to #16. No reply from it has been read yet.
- Scratch worktrees from merged work remain in both repos. The removal guard refuses a HEAD that is on no remote.

## 4. Live sessions this session started

No separate sessions. Three subagents run inside this session and end with it; each has been told to commit work in progress and keep a report file:
- #54/#55 worker (scoped-worker): running. #54 committed, #55 in progress.
- Live serial fading worker (scoped-worker): running, edits uncommitted at the time of writing.
- Split workload worker (scoped-worker): running, edits uncommitted at the time of writing.

You can't message them. If one has stopped, read its report file and branch, and start a fresh worker in the same worktree.

## 5. Peer sessions on the same problem

- `tyr-pi-cluster-saga-1222-0928`: runs the cluster; took over from `tyr-pi-cluster-saga-1220-1430`. Fixed the false scratch kills, added continuous refill, and made an exhausted task non-fatal, all in greybeard-pi-cluster.
- `conformance-desk-1220`: reports conformance status to Alex. No fixes.
- Codex on Munin: mARScom-modem PR #44; mARScom#11 to #16.

## 6. Alex's rulings in this task

- Stage 8: "1 h per mode on air (Recommended)". No standard requires it; it is a project criterion. Carried by mARScom#8.
- "91 now, M7 separately": #2 closes on the 91 runnable lines. "we are not working on wavefors larger than 3k at this time": #19, #20.
- "Yes, both paths (Recommended)": file and live receivers are both in scope.
- Live receivers always deliver decoded bytes with a quality reading; gates are advisory. #39, #40.
- "ok those are coding tasks not dsp or compute loads. why were you using gangleri?" and "the 4800 and 3600 sound like compute loads, are you gedtting me?": coding and short tests on Saga; full-length runs and passes over the lines only through the x86 cluster. No issue.
- 2026-12-22, as relayed by the cluster lead and not heard by this session directly: "these jobs need ot be broken up in to smaller chunks by the agents that submited them hand back any job who's projected runtime per chunk is greater than one hour per chunk, also make agents justify the memory they are blocking so that single workloads can be distributed." Carried by the split branch.
- "Codex merges" (its 12 audit PRs). mARScom#11 to #16 are Codex's. "12 and 16 are engineering and stanag questions right?": decide those by the standards, don't ask him.
- "Wait for cluster": choose the e17 partner station after M3. Carried by mARScom#8.
- Codex CPU-isolated windows on Gangleri: standing yes.
- Gangleri's station services stay stopped (all but gps-pps); restore only on his word.
- Codex owns the suite: push to a suite repo only on his word (`~/mARScom/CLAUDE.md`). Earlier fix branches and PRs for #2 were pushed as part of this task.

## 7. First steps

1. Reply `ack <brief path>` to `tyr-lead-ale-public-orchestrator-1220-2203` with your first step.
2. Read the standing file.
3. Read the three report files and branches in section 3. The workers are told to message you when they finish; confirm which are still running by asking the old session while it is up.
4. Take the split first, because the pass is stopped on it: audit the branch, rerun its tests, check the bundle hash twice, open the PR, and send the pins to `tyr-pi-cluster-saga-1222-0928`. Run it at pin 60 to find every other failing row.
5. Audit #56, #54, #55 and the live fading fixes; merge them into `integration/full-110-61`; build, run the suite; then a second full pass at that pin. M3 can't complete on pin 60.
6. Update the roadmap comment on modem#2, and add the live 300L and 150L results to #33 and #31.
