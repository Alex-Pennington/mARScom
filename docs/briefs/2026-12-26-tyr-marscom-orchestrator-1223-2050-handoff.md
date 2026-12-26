# Handoff of tyr-marscom-orchestrator-1223-2050, 2026-12-26

**All work is paused. Alex, 2026-12-26, about 20:22 UTC: "pull your workers back and wait". Start no worker, test, merge or station step until he says to go on.** The harness is being audited (his words: "the harness is being audited, look at the repo issues"). Reading is allowed.

## 1. Task as launched

- Coordinate the mARScom suite. First orders: clean the worktrees, then the brief `docs/briefs/2026-12-23-tyr-marscom-audit-1222-e3d7-handoff.md` on branch `pool/marscom-audit-1222-e3d7`.
- Current goal, set by Alex: `/goal ROADMAP.md 20261226`. `ROADMAP.md` in this repo is the only roadmap. Work through its five steps. Step 1 is T6 on both stations.
- `/loop 30min status report`: the timer ends with the old session. Set it again. The answer is 3 or 4 short lines: step x of 5, complete, now, next, and whether he must do something.

## 2. Done and merged on 2026-12-26

- Station #103, #105 (contains #98, #100, #101, #102: fresh build from source, installer without gaps, the T6 steps on installed stations), #107 (records guard in the fresh setup).
- Web #30, #31, #34 (net screen shows `j/k Pick station`; `keymap.py --check` fails when an action key is shown nowhere). Audit #14, #15. Apps #36, #37. Contracts #17 (harness layers, `check_harness.py`).
- New repo `Alex-Pennington/mARScom-harness`: #1 (83 T6 files moved, each identical to its source), #2 and #3 (`WHY.md`: Alex's reasons for the harness), #4.
- The full install test with `--fresh` passed: Station run 51972817810.

## 3. Open, and where

Worktrees are `<repo>/.claude/worktrees/<name>` below `/home/rayven/mARScom`.

| Item | Where | State |
|---|---|---|
| **Audit and simplification of the harness** | mARScom-harness issues #6 to #23, PR #24 (`claude/focused-maxwell-10bd8z`), and the plan `docs/harness-simplification/HANDOFF.md` on `docs/harness-simplification-plan` | Written by a cloud session that Alex started ("mARScom harness repository assessment"). Not ours: do not message it, push to it or merge it without his word. It lists checks that ran only on GitHub and have no local target, and says that the owner decides |
| **T6 runs T0 and T1 on Munin** | Station #108 head `5d42dff`, Harness #5 head `93808ba`, worktrees `t6-munin-1226` | Alex chose "Yes, on Munin". Worker stopped in the middle. Written, with the repairs of main merged in and `t1:110d-full` left out. **Not proven:** the full green run, the stop on a red test, a killed connection, a changed tree. Issue #6 examines these two PRs together: read it before more work |
| **Version list for T6** | Index #56, `pins/t6-harness-1226` @ `9ed520f`, worktree `t6-harness-1226` | Do not merge as it is. Needs the Station pin at `d213506` or later, the harness pin at `46d1d02` or later, #57 (one map line), a new epoch and a new receipt from two assemblies that agree. Then a T0 and T1 run in which every case passes |
| Map line for `station_scan.sh` | Index #57, `fix/setup-red-1226` | Merge into #56 together with the harness pin; alone, `check-path-map` fails |
| Superseded by #56 | Index #54, #55 | Close when #56 is merged |
| Removal of the second copies of the T6 files | Station #106, Web #32, Audit #16 | After #56. Station still changes its own copy of `tools/harness_targets.json`: compare again before removal |
| Checks on each pull request | Index #53 first, then Web #29, Apps #33, Network #17, Link #17, Contracts #12, Station #97, Modem #87, Audit #12 | Read, sound. Were to wait for T6. Alex now wants tests off GitHub, and the audit covers this: do not merge without looking at issues #9 to #13 |
| Message rules for each service | Apps #38, Network #19, Contracts #16, Station #104, worktrees `form-module-1226` | Drafts. Not before T6 has passed |
| Net screen: Tab between the lists | mARScom-web#33 | "for later" (Alex). After T6 |
| Lone issues | mARScom-link#16, mARScom-network#16 | Not started |

**T0 and T1, last complete result** (run 51983963970, old pins): 47 of 49 `t0:`/`t1:` cases passed. `t0:store-guard` was red and is repaired. `t1:110d-full` was stopped: it was never in the old T6. Also red: `unit:install-gaps` (repaired), `browser pair` (7 tests, red since a rule of 26 November, not in T0, T1 or T6) and `summary-page-without-cluster` (red on purpose). A GitHub job can be green while a case in it is red: count the `CASE ... rc=` lines.

**Before T6 starts:** stop `marscom-tests.slice` on both stations. Give Alex the SSH command and address for the live view of each station's page. Say which checks T6 loses, if any. Start commands are in the text of #56.

**A review of the harness** (2026-12-26, read only) found these, still open: a message that did not arrive can end as "logged, not failed" (an old ruling of Alex, greybeard-ale#190, so his decision); T3's second direction does not run after an excused miss; T3 does not compare the text of the message; `e2e-real` runs in no tier; 271 layer exceptions; `agent_walk.py` has 7,900 lines.

**A review of the screens** found these, not yet brought to Alex: at first start the F-key bar shows keys that do nothing; in Station setup four entries of the left column have a blank key; MAIN shows the TUNER letter without a tuner; Ctrl with +, - and 0 is named only on the key help page. 15 more navigation cases are closed by his rule in section 6.

**Computers**
- Munin: our tests have priority. The x86 cluster work there is paused for us. When our tests are finished, run `./fleet x86 set x86-munin --slots 4` in `/home/rayven/greybeard-pi-cluster` and check `ready`. Keep about 8 threads, never more. Nothing of ours runs there now. Test folders: `~/marscom-tests-1226/`. The listener on port 4101 is not ours.
- Gangleri and Har are for our work only. Nothing of ours runs there now.
- Saga: no suites.

**Worktrees of this session that can go when their work is merged:** `*-1226` in all repos. Not of this session: index `handoff-1224*`, `pins-6`, `proof-5`; Station `radio-head`; Web `nostation-5-web`; Apps `fix-19-core-memory`.

## 4. Live sessions this session started

None. The last worker was stopped on Alex's word.

## 5. Peer sessions on the same problem

- "mARScom harness repository assessment" (cloud, started by Alex): mARScom-harness #6 to #24, see section 3.
- `tyr-pi-cluster-slots-all-1226-1612`: cluster slots. It knows that Munin, Gangleri and Har are ours for now. No fix in our repos.
- `tyr-cluster-window`: cluster. No fix in our repos.

## 6. Alex's rulings in this task

The full list, one file each, is the memory index of this workspace (loaded at start). Read the files that it names before any question to him. These govern T6:

| Ruling | Carried by |
|---|---|
| "We have a harness because it's easy to have everything a human doesn't touch work perfectly. And the harness makes sure that the part that I'm going to use works perfectly, too." | mARScom-harness `WHY.md` |
| T6 is never weakened to pass. Repair the program. There is one T6, the old one that ran on the stations; nothing else is called T6 until it has passed there | mARScom-harness `RULES.md` |
| T6 has its own repo with layers and rules: "Yes, create it", "Yes, that is it" | mARScom-harness, mARScom-contracts `v1/harness.md` |
| "Any changes that you make have to take what existed before and turn it into a layer separated test harness that does the same" thing. "That's the first step." | mARScom-harness #1, then the repairs one at a time |
| The harness presses the keys and reads the tags, not the words of one language. A test in the cloud and on a station by SSH is the same test with another address | mARScom-harness `RULES.md` |
| Each key that does a specific action is shown on the screen (bottom row, left column or text). Tab, arrows, Enter and spacebar need no entry | mARScom-web #34 |
| Everything on his T6 list can be done with keys that are shown | reviewed, no gap left except the open items in section 3 |
| "No, keep j and k" on the net screen; Tab between the lists later | mARScom-web #34, #33 |
| When a screen changes, the guide and the other parts change with it. That is why the repos are split | `RULES.md` of each layer; checks in T0 |
| T6 runs T0 and T1 itself on Munin, not GitHub | Station #108, Harness #5 |
| T6 skips MELPe voice | memory `t6-never-weakened` |
| Radios on dummy loads at 5 W: standing permission. More power, an antenna, the Radioberry, or the tuner in the RF path need his go | memory `standing-grant-to-operate-radios` |
| Workers do the work and the searching; the coordinator keeps a small context | no issue |

**How to talk to him:** one or two lines, Simplified Technical English, one short question in a dialog, no worker details. A statement is not an order for a large change: say it back and get his yes.

## 7. First steps

1. Reply `ack docs/briefs/2026-12-26-tyr-marscom-orchestrator-1223-2050-handoff.md` to `tyr-marscom-orchestrator-1223-2050`, with your first step.
2. Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md`.
3. Section 4 has no live session to confirm.
4. **Wait for Alex.** While you wait, read mARScom-harness issues #6 to #23 and PR #24 against section 3. Compare them with Station #108 and Harness #5.
5. When he says to go on: tell him in one line how the audit and the T6 work fit together. Then finish Station #108 and Harness #5, then Index #56, then T0 and T1, then T6.
