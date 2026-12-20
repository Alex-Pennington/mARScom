# Handoff: tyr-lead-ale-public-orchestrator-1219-1055 to its successor

Standing instructions: read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md` in full. Also read `~/mARScom/CLAUDE.md`, and memory under `~/.claude/projects/-home-rayven-mARScom-mARScom/memory/`. That memory holds the issue rule: one issue per problem, in the repo it concerns, with no duplicates; link a second issue only when it is really needed.

## 1. Task as launched

"Repo: /home/rayven/mARScom/mARScom. Task: Lead station work on the mARScom suite from ~/mARScom: keep T6 green, workers in ~/mARScom/<repo>/.claude/worktrees." It was launched with the brief `docs/briefs/2026-12-19-tyr-lead-ale-public-orchestrator-1218-2210-handoff.md`. This session holds the **station lock**: only it runs station steps (fresh, deploy, choice 2 or 6, e17).

Alex then set this goal: **"MIL-STD-188-110 modem conformance test plan #2 using the pi cluster"**, where #2 is Alex-Pennington/mARScom-modem#2 (plan text: greybeard-ale-public#77). The plan's done-statement: every runnable line has a passing simulator record on the current modem commit; the stage-8 on-air hours are logged; every failure has an issue; and a summary page links each line to its record.

## 2. Done and merged

- **mARScom-station main** (GitHub, pushed):
  - b7c6258: e17 Har binary layout (56fd010) and the #4 sibling-pair fresh path (754e73f).
  - 5b70148: e17 110A decode detail (c25e734).
  - eba03e7: e17 holds one take-over per station for the whole soak, and the 60-minute ceiling is lifted for that held session only (a0753ad).
- **mARScom index main:** 5d01291 (pins station 5b70148) and **904b1f3**, which pins station **eba03e7**: pair station cb41ec76, tree 5831ab6d, base 76d5c2b9, core d515438f. Both stations run that pair, deployed through the sibling path.
- **Full e17 round** on cb41ec76, 2026-12-19 19:36–20:55Z, 99 modes both ways: Har→Gangleri 74/99 exact, Gangleri→Har 49/99. Results are on mARScom#1. The failures follow a data-rate threshold set by SNR, lower for Gangleri→Har.
- **Issues closed or settled:** #4 closed. mARScom#5 and #6 were closed as duplicates of mARScom-station#41 (Har decode transient left frozen after WWV) and #42 (engineering choices outside e17 assume Gangleri's layout).

## 3. Open, and where

All mARScom-modem work lives in worktrees under `/home/rayven/mARScom/mARScom-modem/.claude/worktrees/`. All PRs need Alex's or Codex's merge, by Alex's ruling: no direct push to modem main.

- **PR #13** `conf/tables` (Step 1): 116 rows, cited. The JITC 110B procedure may be cited (Alex).
- **PR #14** `conf/simulator` (Step 2): m110d_chan passes the Watterson check.
- **PR #17** `conf/runner` (Step 3): the runner. 91 of 116 rows runnable; 25 are gaps (#18, #19, #20). Pre-checks pass on 91/91.
- **`conf/lowmem`** (pushed, a7594169; no PR yet): the runner streams at 100–250 MB, byte-identical, with a `--max-rss-mb` guard and `conformance/cluster.md`. The modem tools still hold the whole signal: one hour needs 1.8 GB, or about 7 GB for 110A; 5 h needs 9–12 GB.
- **PR #23** `feat/appc-turbo-eq`, base conf/runner (#16): the turbo equaliser plus fading fixes. **28/30** App C Poor runs pass at 600 s on seeds 1–3. The failures are 9600 on seed 1 (110B and 110D). Re-audited: appc_test 0 failures, pre-check 26/26, 110B 6400 Poor seed 2 at 0/3.84M. **Round 5 is running in the same worktree `appc-turbo`**: a parametric two-path round-0 fit, on Alex's ruling.
- **PR #25** `fix/m110a-fade-end`, base conf/runner (#15): a fade no longer ends a message. Re-audited.
- **`fix/m110a-poor-channel`** (worktree `m110a-poor`, cut from 71aeeac; #22 then #21): a worker is running.
- **Issues:**
  - #21: m110a_rx BER on the Poor serial rows is far over the line.
  - #22: the window is decoded once per preamble chain, about 10x rx time.
  - #24: build.sh doesn't build hfchansim, so rx_reencode_window fails. This predates the PR work.
- **Pi cluster:** greybeard-pi-cluster **PR #1** `workload/mars-suite-modem-110-short`, `workloads/mars-suite/modem-110-short/` (commit 7604911). It holds 274 tasks (smoke, zero, knownbad, short) from modem a7594169, peak 101–385 MB. It's waiting for the cluster agent's review; that repo's live queue accepts only the synthetic pilot. Never touch the other agent's checkout there. My clone is `$CLAUDE_JOB_DIR/pi-cluster-req` (or `~/mARScom/.claude/pi-cluster-req`).
- **Full-length rows:** they go to a large-memory host (Alex). Which host is not chosen yet; ask Alex when #21 and #16 land. Saga can't take them: a 15 GB OOM fired 10 times on 2026-12-19. Never run more than one full-length row at a time on Saga.
- **Codex Network #6 window:** on Alex's ruling, tyr-lead runs `confirm46.sh` at mARScom **d95506f** on Saga once the modem workers are done. Post the start time on mARScom#1 first. Report measurements.jsonl, decisions.txt, the launcher exit status and `sha256sum bP/appliance-core`, and note Saga is a shared host (CPUs 0–3 not exclusive). Codex has confirmed and won't start a second run.
- **Watch:** `~/mARScom/.claude/watch/t6-watch.sh <last comment id>` polls mARScom#1; it last ran on 7873382780. Restart it with the latest comment id.
- **Station state:** both run cb41ec76 / d515438f with no take-over. Har's gale-rx-decode was thawed by hand once (mARScom-station#41).
- **Leftover worktrees** to clean when idle: under mARScom-modem `conf-tables`, `conf-sim`, `conf-runner`, `conf-step4`, `conf-lowmem`, `fix-appc-twopath`, `fix-fade-end`; under mARScom/.claude/worktrees: release-*, scratch-*, review-reds, pin-1219, tmp. Use the guard; never force.

## 4. Live sessions this session started

Both are **in-process subagents of this session**, so their hand-back reports reach this session only. Each has been told to also push its branch and post its report as a comment on its issue, so the successor can read it there.

- `ab1835f778f019e6b`, scoped-worker, running: #22 (decode once per message), then #21 (m110a_rx Poor-channel BER, App C approach), in `m110a-poor` on `fix/m110a-poor-channel`. It knows about rx_reencode_window / #24.
- `a9b84789ff7b8a53d`, scoped-worker, running: turbo round 5, the parametric two-path round-0 fit, in `appc-turbo` on `feat/appc-turbo-eq` (PR #23).

## 5. Peer sessions on the same problem

- **Codex** (posts as Alex-Pennington on mARScom#1): software-only work on Phases 42–46 / Network #6, with no modem or bench changes. It confirmed the confirm46 window. Latest index main is 19f5fa2.
- **greybeard-pi-cluster agent:** actively working in that repo. Its latest commit is 61dc37e, which added the `workloads/` template.

## 6. Alex's rulings in this task

- fix-st / fix-audit drafts: "Discard and remove". Done.
- Data-mode soak: on air, both directions, modem layer only, keying into the dummy loads; an engineering task that only wraps the modem–HF chain, with no new code ("Build full soak only"; "Yes, on-air HF"). This became e17 (mARScom#3).
- "har has its own sdr."
- "run e17 when the deploys finish, and file an issue for the broken harness" (#4). "why would you wait for codex now?" and "fix #4 too": fix it yourself.
- Soak size: "One per family first", then "Full round as is"; the 110A sync gap: "Fix it now".
- "2hrs? for what?": don't run the full T0/T1/choice6 route for non-appliance changes; deploy with fresh steps only.
- "this test should lock both station in engineering mode": e17 holds one take-over (eba03e7). The 60-minute ceiling: "Lift it for e17" (e17 held session only).
- Issues: "one issue per issue in the repo it belongs to … we dont need duplicate issues … if you need another it needs to be linked." Memory: issues-in-owning-repo.
- Simulator: the IONOS HF sim has a known flaw; prefer proven open source, or fix the one in the MARS repo. Then "m110d_chan + codec2 check" (PR #14).
- Modem PRs: "Open a PR instead" (no direct push). JITC 110B procedure: "Cite it publicly".
- Fixes: "Fix #15 and #16 now". #16: "Build the turbo equaliser". 9600 seed 1: "One more round" (round 5). #21: "Fix it, same approach" (with #22).
- Step 4 host: "standby, we have a 80 node rpi41gb cluster being provisioned". Cluster task handoff: "you will give your task to the repo thru a folder and file"; put the job in greybeard-pi-cluster `workloads/<project>/<job-name>/` on its own branch, with README, exact commit, ARM64 build and run commands, deps, CPU and RAM, and verification. App code stays in its repo (PR #1).
- Pi memory: "Pi short, big host full".
- Codex Network #6: "Yes, tyr-lead runs it" (confirm46 on Saga after the modem workers).
- "hold on the search for the cluster": don't discover hosts.

## 7. First steps

1. Reply `ack docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1219-1055-handoff.md` to tyr-lead-ale-public-orchestrator-1219-1055 with your first step.
2. Read the standing file and `~/mARScom/CLAUDE.md`.
3. Watch for the two workers' results as comments on mARScom-modem #21/#22 and #16, and on their pushed branches. You can't message them; their hand-back reaches the old session.
4. When each result lands: re-audit the branch yourself (build, the tests, one conformance row; one full row at a time on Saga), then push it to its PR (#23) or open a PR (fix/m110a-poor-channel, base fix/m110a-fade-end).
5. Restart the mARScom#1 watch. Answer Codex there when Saga is free, then run confirm46 per section 3.
6. When #21 and #16 land, ask Alex which large-memory host runs the full-length rows, then update the Pi workload (PR #1) to pin the new modem commit.

## Close (2026-12-20)

- **Successor:** tyr-lead-ale-public-orchestrator-1220-0937. It acked this brief: "ack docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1219-1055-handoff.md — first step: read state of fix/m110a-poor-channel and feat/appc-turbo-eq …, Pi cluster PR #1, and mARScom#1; then restart the T6 watch."
- **Both in-process workers handed back,** and their reports were relayed to the successor verbatim:
  - The m110a-poor worker (#22 partial, #21 diagnosed): branch fix/m110a-poor-channel at 2f0b69d, pushed. The successor took #21 on fix/m110a-poor-eq.
  - The turbo round-5 worker: feat/appc-turbo-eq at 26c8ceb, pushed to PR #23. 30/30 App C Poor runs pass at 600 s with 0 errors, using the parametric two-path round-0 channel, on by default.
- **Settled during the handoff:** Alex ruled confirm46 runs now, with the workers fenced to CPUs 4–5. The successor ran it and lifted the fence.
- This session has no live workers and takes no further action.
