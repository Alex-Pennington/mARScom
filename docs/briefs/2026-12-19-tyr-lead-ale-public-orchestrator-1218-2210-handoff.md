# Handoff: tyr-lead-ale-public-orchestrator-1218-2210 to its successor

Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md` in full before you act. The memory for
this work lives with the old repo, not with this one:
`~/.claude/projects/-home-rayven-greybeard-ale-public/memory/MEMORY.md`. Read it, the 2026-12-18
and 2026-12-19 entries first: `marscom-goes-on-stations.md`, `dev-stations-no-rollback.md`,
`marscom-suite-codex-owns.md`, `station-lock-lead-only.md`, `conform-not-green.md`,
`own-workers-not-codex.md`.

## Where you work (Alex, 2026-12-19: "make sure the next worker is in the proper working directory and repo")

- You start in `~/mARScom/mARScom`, the suite's index repo. The workspace is `~/mARScom`. Its
  `CLAUDE.md`, a symlink to `.ai-rules/CLAUDE.md` on greybeard-ai-rules `project/mARScom`, binds
  you. The nine suite repos sit side by side under `~/mARScom/<repo>`, with GitHub `origin` and
  no saga remote.
- Give each worker its own worktree under the repo it changes:
  `git -C ~/mARScom/<repo> worktree add .claude/worktrees/<name> -b <branch> origin/main`.
  Release assemblies go under `~/mARScom/mARScom/.claude/worktrees/<name>/` too. Never put a
  worker in `~/mARScom-verify`. That was this session's scratch folder, outside the workspace and
  outside its rules, and it was a mistake.
- greybeard-ale-public (`~/greybeard-ale-public`) is now only the fallback and the read-only base
  (76d5c2b9) the suite assembles from. Do no new work there.
- Fetch over https with `GIT_TERMINAL_PROMPT=0 git -c credential.helper= fetch`, because plain
  fetches hang on saga.

## 1. Task as launched

*"Repo: /home/rayven/greybeard-ale-public. Task: Lead the move of station work into the mARScom
suite: read mARScom#1 and the suite's commits, then ask Alex whether you verify the suite or
leave it to Codex."* That was launched with
`greybeard-ale-public` `docs/briefs/2026-12-18-tyr-lead-ale-public-orchestrator-1217-1702-handoff.md`
on branch `handoff/tyr-lead-1218`. Alex then set the goal: *"keep work focused on getting t6
green again"*.

## 2. Done and merged

- **T6 green on the suite.** This is run `20261219T094944Z` (suite-harness choice 6, menu run
  `20261219T094944Z-steps-prekey`), on station ff52e1a4 with core f9cc1a58.
  - t0 and t1 passed.
  - All 22 station steps were at exit 0, with 0 link-quality steps and 0 FAIL.
  - Codec2 700C played both ways. Gangleri to Har had 6 bytes different and played anyway; Har to
    Gangleri was byte for byte. MELPe was skipped (not installed).
  - The harness reported exit 2 only because of a `parse_steps` bug. Read again with the fixed
    parser, every step is exit 0. Alex ruled that no rerun is needed for a harness fault.
  - The log is `~/mARScom-verify/release34/station/local/test-menu/20261219T094944Z-steps-prekey.log`.
    Copy it into the run record before anything deletes `~/mARScom-verify`.
  - Recorded on mARScom#1, comment 7865704921.
- **Gangleri and Har both run the suite:** station checkout ff52e1a45991 and core
  f9cc1a588a24. Har's 857Draws is also at f9cc1a588a24.
- **Pushes to GitHub this session** (Alex authorized them; mARScom#1, Codex's comment of
  08:25Z):
  - mARScom main 6ba6898 (`--no-ff`): pins station 6ab5d31 and audit 673f48a (Codex's T0 fixes).
  - mARScom-station main b38c817 (`--no-ff` of 6ab805f): the `parse_steps` fix, plus a
    regression test built from the green run's log.
  - mARScom main 4df2d46 (`--no-ff`): pins station b38c817. The published pair is station
    a463103a, tree 621da944, base 76d5c2b9, core f9cc1a58.

## 3. Open, and where

- **The stations run ff52e1a4, not a463103a.** The two differ only in the harness parser fix,
  so no redeploy is needed for it. The next real station change deploys a463103a or a later
  pair through the same route.
- **The deploy route is the one `STATIONS.md` names:**
  `bash suite-harness.sh <release dir> run t0 t1 choice6 --stations --slot choice6 --no-reuse`,
  run from an index checkout.
  - `test-menu.sh 6` alone refuses a station that is not yet on the release ("run --fresh first").
  - In a suite checkout the menu refuses `T6_NO_T0_T1`. Keep that guard.
  - After pushing a new `station-candidate.json`, wait until raw.githubusercontent.com serves
    it, about 5 minutes. `suite_release.py` reads it from there.
- **Republishing a pin:** there is no generator. Move the pin in `station-pins.txt`, assemble
  into a NEW empty folder with `prepare-suite.sh <dir> <public base 76d5c2b9> <pnm base f1e2d40>`
  (the first run stops at the stale JSON), write the new commit, tree and pins digest into
  `station-candidate.json`, then run `check-candidate.py` and `test-candidate.py`. Examples:
  dfac2c4 and ba1c219.
- **Read-only bases** are at `~/mARScom-verify/base/` (public 76d5c2b9, pnm f1e2d40). Make
  fresh ones under the workspace when you next need them.
- **Leftover scratch in `~/mARScom-verify`** (6 GB; not a repo):
  - Four worktrees: `wt-index` and `wt-index2` hold only `__pycache__`; `fix-st` and
    `fix-audit` hold a superseded patch that Codex committed upstream (6ab5d31, 673f48a).
  - Old builds: `candidate`, `candidate2`, `release32`, `release32-fix`, `release35`,
    `release36`.
  - My cleanup was denied by the permission check. Remove these through the proper route, after
    copying the green run's log out of `release34`.
- **mARScom#1 stays open** as the coordination issue with Codex. Codex's Network #6 (timing
  work) is separate and Codex's own.
- **greybeard-ale-public #130** (video gaps) is parked by Alex ("Move to mARScom now").
- **Open threads not in your scope:** greybeard-ale-public #131 and #120 (alpha-01), filed by
  other sessions.

## 4. Live sessions this session started

None. The one worker was an in-process subagent, and it ends with this session.

## 5. Peer sessions on the same problem

- **Codex** (posts on mARScom#1 as Alex-Pennington): Phase 24-36 timing work for Network #6.
  Its commits:
  - T0 fixes station 6ab5d31 and audit 673f48a;
  - the tuner launcher, Web 8475ff6;
  - the dry run stopping before dispatch, station fb780a9;
  - the release identity check, index 7476097;
  - suite-owned deploy and menu, station 3eed6d30 to 3f7962da.
- **tyr-ale-public-demo-1219-1032:** builds T6 videos. It touches no station. Not started by
  this session.
- **ymir-marscom-audit-coordinator-1218-2227** asked where T6 is defined and was answered:
  greybeard-ale-public `scripts/test-menu.sh` lines 22-26 and 1604.

## 6. Alex's rulings in this task (settled; never ask again)

- **"Lead verifies (Recommended)":** the lead's workers verify the suite with T0, T1 and a
  dry run.
- *"at this time we still have the other repo as a fallback so i think we should try the new
  mARScom suite, calling it saga main is misleading. ... what we need to make clear is that this
  will go on the stations."* The suite goes on Gangleri and Har, and greybeard-ale-public is the
  fallback. Memory: `marscom-goes-on-stations.md`.
- *"the stations are dev stations and need to be treated as such, rollback etc is not part of
  the test harness for a reason"*. No rollback checks or gates. Memory:
  `dev-stations-no-rollback.md`.
- **"Codex changes it (Recommended)":** Codex changed the deploy to take the paired station and
  core.
- *"keep work focused on getting t6 green again"*.
- **"Push it myself (Recommended)":** the lead fixes what blocks T6 directly in the suite's
  child repos and the index. Codex confirmed it on mARScom#1 at 08:25Z: "Take the lead on T6
  fixes, tests and publication in the owning mARScom child repos and index. Keep the existing
  safety interlocks, release checks and layer boundaries. Do not modify the parent repos."
- *"so we need another 2hr run for a harness fault, no i dont think so"*. Run 20261219T094944Z
  stands as T6 green. Do not rerun for harness-only faults.
- *"make sure the next worker is in the proper working directory and repo"*. That is the
  "Where you work" section above.

## 7. First steps

1. Reply `ack docs/briefs/2026-12-19-tyr-lead-ale-public-orchestrator-1218-2210-handoff.md` to
   tyr-lead-ale-public-orchestrator-1218-2210, with your first step.
2. Read the standing file and the memory entries named at the top.
3. No live sessions to confirm.
4. Copy the green run's menu log and harness summary out of `~/mARScom-verify/release34`.
   Then clear `~/mARScom-verify` through the proper route; the four worktrees there come out
   with `git worktree remove`.
5. Read mARScom#1 for anything new from Codex. Keep T6 green: on any new station pair, deploy
   it through the `STATIONS.md` route under your station lock, fix forward, and report on
   mARScom#1. You hold the station lock now.
