# Handoff: tyr-lead-ale-public-orchestrator-1220-0937 to its successor

## 1. Task as launched

> Repo: /home/rayven/mARScom/mARScom. Task: Lead mARScom station work and drive mARScom-modem#2 (110 conformance) to done: re-audit the two running workers' branches, Pi cluster workload PR, confirm46 window for Codex.

Launched with brief `docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1219-1055-handoff.md` (branch `handoff/tyr-lead-1219` on origin). Hold the station lock.

**Goal (an active Stop hook):** "MIL-STD-188-110 modem conformance test plan #2 using the pi cluster", where #2 is Alex-Pennington/mARScom-modem#2 (plan text in greybeard-ale-public#77). Done per plan §7:
- every runnable table line (91: 33 serial, 26 App C, 32 App D) has a passing simulator record on the current modem commit;
- the stage-8 on-air hours are logged;
- every open failure has an issue;
- a summary page lists each line with its result and a link to its record.

## 2. Done and merged

- **mARScom-station:** e17 forensic metadata (`tools/eng_direct.py`): radio telemetry on TX and RX, modem metadata kept, recordings private. Merged `--no-ff` as 3326819 on station main and pushed to GitHub. Station #4 comment posted. **Not deployed yet.**
- **mARScom-modem `conf/runner`, ee3b5c3** (merged by Codex): PR #26 low-memory runner, PR #27 stepped known-bad (10/20/30 dB), PR #28 resumable batch runner (`batch.py`, `batch_status.py`, `batch_submit.py`).
- **greybeard-pi-cluster PR #1** merged at 452a0fc: workloads `mars-suite/modem-110-short` (274 tasks) and `mars-suite/modem-110-peak` (5 tasks), schema v2, bundle f20bf647 (numpy 2.1.3 cp313 aarch64, no scipy). **PR #20** merged at 234d6ad: floors. Registered manifests: short 3d12e63a… (floor 675, cap 448) and peak 30c46388… (floor 690, cap 480). Pi pin: modem 740c967.
- **Pi results:**
  - Peak: 5/5 verified. Selfcheck passes on physical ARM64. Max RSS 293.6 MiB. The smoke received_sha256 matches x86.
  - **Primary 274/274 accepted** (request 1797797441279300986-e8bc8f95e0a5): zero 91/91 PASS, known-bad 91/91 failed as the controls should, short 79 PASS / 12 FAIL. All 12 failures map to issues (#30, #31, #33, #34, #35).
  - The soak is running (request 1797800762428311605-e38cd97db7d9).
  - Codex independently verified the aggregate (TSV sha dc25ee09…).
- **Codex Network #6 windows**, run on request: confirm46/47/48 and diagnose47 on Gangleri (CPU isolation is a standing yes), Phase 49/50 plus reversed Phase 50 on Munin. Codex published through Phase 50 and asked for nothing more.

## 3. Open, and where

**Modem integration pins** (mARScom-modem, origin):
- `integration/full-110-52` 0b815b7 = Codex b3d937d + ee3b5c3 + fix/m110a-gate-speed. This is what Gangleri's shakedown pass runs.
- `integration/full-110-55` 740c967 = 0b815b7 + `conf/runner-no-scipy` ff70016 (scipy-free, dispatch-independent, selfcheck, `--modem-commit`/`--no-git-metadata` for #29). This is the Pi pin.
- `integration/full-110-56` **a5ab69c** = 740c967 + `fix/appc-doppler-shift` 5003ce0 (#30, re-audited: 4 shift and 2 sweep rows pass with 0 errors; appc_test, ctest and pre-checks OK). This is the newest pin.
- Worktrees under `/home/rayven/mARScom/mARScom-modem/.claude/worktrees/`: pin-53, pin-54, pin-55, pin-56, full-pin, pi-pin, conf-noscipy, conf-batch, conf-knownbad, appc-doppler, m110a-eq, m110a-gate, m110a-mode, m110a-4800, and older ones. Clean them up when idle.

**Open fixes:**
- **#31 (150L false mode) and #33 (MMSE for 300L/150L):** branch `fix/m110a-150l-mode` (2ddcb35+), worktree `m110a-mode`. The D1/D2 weak-read repeat test (adb4f4a) and MMSE repeat combining (8019e16) are done. A worker (this session's subagent) is calibrating the 150L/300L gate with a false-accept table, then seed-1 600 s plus one 3600 s run of each, then regression (33-row pre-checks, byte identity against 0b815b7, ctest compared with 0b815b7). It posts status on #31 and #33.
- **#34 (4800 bps on 2 ms 0.5 Hz fading, BER 0.14):** branch `fix/m110a-4800-fading` from a5ab69c, worktree `m110a-4800`, on CPUs 4–5. A worker (this session's subagent) is running. It posts status on #34.
- **#35 (110D WID2 long, 3-path static, drops the last 912 bits, no EOM):** filed, with the same count on x86 and ARM64. **No worker yet.** Dispatch one.
- **#32 (cross-architecture repeatability):** known-bad error counts differ on ARM64 against x86 (110A 2 ms 5 Hz 2,692 vs 3,041; 110B 30 dB step: ARM64 decoded nothing). Clean decodes match. Codex is doing the analysis and asked that no reference run or relay be done. Records for conformance stay x86 (Gangleri) until it's fixed.
- **#29:** fixed on conf/runner-no-scipy; it closes when that merges.
- **Modem PRs** awaiting Alex or Codex merge: #13, #14, #17, #23, #25. No PRs are open yet for fix/m110a-poor-eq, fix/m110a-gate-speed, conf/runner-no-scipy, fix/appc-doppler-shift or fix/m110a-150l-mode. Open them, based on the right base, when each is final.

**Gangleri full-length shakedown pass** (station services stopped, kiosk off, status bars on tty1):
- Control: `~/conf-run/conf-run start|drain|stop|status|restore` (user mint).
- Source `~/conf-run/src` at 0b815b7; state `~/conf-run/state`; the old 3ca1b7b state is kept at `~/conf-run/state-3ca1b7b`.
- Records self-push over a dedicated deploy key to mARScom-modem branch `conformance/full-records`.
- At 13.1% (27/91 done, 18 pass, 9 fail, all failures under open issues), ETA about 05:50Z 2026-12-21. When it ends or is stopped, `conf-run` restores the 12 station units listed in `~/conf-run/stopped-units`.
- **Final run plan:** once #31/#33, #34 and #35 land, build the final integration commit (a5ab69c + those), move Gangleri to it (`conf-run stop`, move `state` aside, check out, `JOBS=6 sh build.sh build` plus `cmake --build build/bM -j6`, `batch.py plan`, `conf-run start`), and **use numpy 2.1.3 on Gangleri**. System numpy 1.26 fails selfcheck. Use a venv or pylib, and update `~/conf-run/batch-run.sh` to use it. The batch writes `SUMMARY.md` (§7) with the records.

**Stage 8 (e17):**
- Deploy station 3326819 plus the final modem binaries to Gangleri and Har (fresh steps only), after the full-length run.
- Run e17 rounds for the stage-8 hours with full radio and modem metadata. Log the hours, including the 2026-12-19 99-mode round (19:36–20:55Z).
- Station #4 is still open: Gangleri ALC/SWR read 0; the next e17 round settles it.

**x86 cluster workload `modem-110-x86`:** on hold until greybeard-pi-cluster #18 lands. Then the cluster lead sends the contract (cp312, Munin).

**Watch:** run `~/mARScom/.claude/watch/t6-watch.sh <last comment id>` in the background. It polls mARScom#1 and exits on a new comment. The last id read is 7895002233.

## 4. Live sessions this session started

- Subagent a3d217158bef54f7d (scoped-worker): #31/#33 on fix/m110a-150l-mode. It runs a false-accept batch, then seed-1 runs and regression. Told to post its status and final report on #31 and #33.
- Subagent a082c01485f22ef22 (scoped-worker): #34 on fix/m110a-4800-fading. Running. Told to post its status and final report on #34.

These are in-process subagents of this session. They can't report to the successor; read their issue comments and branches, and dispatch fresh workers to carry on.

## 5. Peer sessions on the same problem

- **tyr-pi-cluster-saga-1220-1430 [24ecf0]:** the cluster controller lead. It registered and ran peak and primary, fixed the controller-side defects (NoNewPrivileges/sandbox preflight on main bec27db, the cache-credit floor fix), and posts aggregates on greybeard-pi-cluster PR #1. Tell it before any re-pin of the Pi bundle. It runs nothing on a board by hand, and new workloads go through PR, intake review and registration.
- **Codex** (mARScom suite owner, via Alex-Pennington/mARScom#1): independent verification and audit tooling only (mARScom-audit `pi-short/full-110-55`). It merged #26/#27/#28 into conf/runner, verified the dispatch fix on AVX-512 EPYC, and is handling the #32 analysis. It makes no submissions. Its input is not a gate.
- tyr-pi-cluster-x86-1220-1626 [5cd579]: works on cluster #18 (x86 confined account). This session hasn't worked with it directly.

## 6. Alex's rulings in this task

- "also codex is waiting on it network6 test": run Codex windows on request (done).
- Network #6 host: "use gangleri".
- "e17 counts as stage 8 hours, all runs should use e17. also metadata! … preserve the radio metadata also, alcx, pwr,snr,sig on rx and tx for forensic audit". Carried by station 3326819.
- "ok in the next cluster issue ask the agent how to submit jobs directly to the cluster" (greybeard-pi-cluster#2, answered).
- Gangleri CPU isolation for Codex: "Yes, do it", then "Standing yes for Codex".
- Munin for Codex Phase 49: "Yes, offer Munin".
- Full-length host: "voror is now gangleri, is it capeble?", then "use gangleri but stop all station services and show the status on the screen while it runs with a bar graph for completion percent and eta".
- "yes but in preservable batches with the ability to stop and restart when needed with out loosing work. also it should have the ability to submit its work and proof itself to the repo. also this is an engineering kiosk system so make sure the entire system is avaliable to this task". Carried by the batch runner (PR #28) and `~/conf-run` on Gangleri.
- "too many cooks": "you are the lead. everyone is subserviant to you. you have a goal. use gangleri to accomplish #2, also use th ecluster if it can be of use." Peers' checks are input, not gates.
- "tell @tyr-pi-cluster-saga-1220-1430 when you update your pin until then it runs the old pin as a test for the soak".
- Earlier, from the 1219 brief and still binding: "Pi short, big host full"; "hold on the search for the cluster"; JITC 110B may be cited publicly; "Fix it, same approach" for #21; deploy with fresh steps only for non-appliance changes, no full T0/T1/choice6; one issue per problem in the owning repo, no duplicates.

## 7. First steps

1. Reply `ack docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1220-0937-handoff.md` to tyr-lead-ale-public-orchestrator-1220-0937 with your first step.
2. Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md` in full, and the memory files under `~/.claude/projects/-home-rayven-mARScom-mARScom/memory/`.
3. Check #31, #33 and #34 for the subagents' latest status, and the branches `fix/m110a-150l-mode` and `fix/m110a-4800-fading`. Dispatch fresh scoped workers into those worktrees to finish whatever the old ones leave. Tell tyr-pi-cluster-saga-1220-1430 you are the new lead.
4. Dispatch a worker on #35 (App D WID2 static tail loss) in a new worktree from `integration/full-110-56`.
5. Restart the mARScom#1 watch from comment 7895002233, and check Gangleri: `ssh gangleri '~/conf-run/conf-run status'`.
6. When #31/#33/#34/#35 are re-audited (you run the suite), merge them into the next `integration/full-110-NN`, move Gangleri to it with numpy 2.1.3, and run the final full-length pass. Then deploy, run e17 for the stage-8 hours, and publish the summary page.
