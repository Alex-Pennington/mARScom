# Handoff of tyr-marscom-orchestrator-1226-2117, 2026-12-27 16:20 UTC

**Standby. Alex, 2026-12-27: "standby", then "stop it now" for the test on Munin. Start no worker, test, merge or station step until he says to go on.**

**First steps of the successor:** read this file, `ROADMAP.md` and the mailbox (section 6). Post one line in the mailbox: your session name, and that you loaded the new Tyr profile (workspace main `3ce69d2`). Then wait. Alex approved this restart in the dialog, 2026-12-27. The restart approves nothing else: not Harness #31, not #32, and no station step.

## 1. Task as launched

- Coordinate the mARScom suite through `ROADMAP.md`. It is the only roadmap. Position: **step 2 of 5**, the open conditions.
- Alex's orders of 2026-12-27: one coherent candidate with exact pins and proofs; then the standalone operator journey and the real readiness gaps; the harness is a guardrail and not a development target; no extra diagnostics without a falsifiable hypothesis; scope and release decisions go to him; **Stage 8 (roadmap step 4) only on his authorization**; all mandatory checks stay.
- Status report every 10 minutes while work runs (`/loop 10min`): 3 to 6 short lines, step x of 5, now, next, what he must do. Paused by the standby. The timer ends with this session.

## 2. Candidate 3: qualified

Index commit `4d5caf1` holds the pins. Later index commits change documents only.

| Repo | Pin |
|---|---|
| mARScom-station | `7287fd7dfa712896d2bfd9f7622a023d52ddc56d` |
| mARScom-web | `4751ff15c117626a0fc8261cd12a680828c9cfff` |
| mARScom-network | `2fafa3c18744f20f1b6491f57590ab1746305645` |
| mARScom-apps | `0eeaa29c87a5940a76dc742e1ce700ae6dbd232d` |
| mARScom-link | `c5b4f1f4a724dcfff4a3d1d55470e1aab774e86e` |
| mARScom-modem | `b2d70973e197953344196055c17b26021c7d690c` (its main is newer: PR 82 and 86 are not in the candidate) |
| mARScom-audit | `e9c6ee566c9c6a58a8e172ed4889ebd049ae60fd` |
| mARScom-contracts | `dd692eab56e23b7b6bbaa85e6fbffdd883acd130` |
| mARScom-harness | `02c00cc3ccb2114fa561ddd714c50a550e27f7bb` |

Assembled commit `dab2a586a2aab33f7c1e3146b70d91f3a0f8d36f`, tree `9c962da2179f4afb81b7c0d2fb107cf265b43d7b`.

| Check | Result |
|---|---|
| T0, Munin | Pass: 32 pass, 0 fail, 1 skip (no lint configuration), 766 s |
| T1, Saga | Pass, exit 0, 3062 s. `made-to-fail/06-failed` and `ale-link/04-failed` fail on purpose |
| Setups of Gangleri and Har | Pass |
| T6 | **Pass, exit 0, all 22 steps in one run**, 14:03 to 15:14 UTC |

Before that pass, two T6 runs failed: candidate 2 at the payload modes step (the installer left out `station_values.py`; Station #130), and the first run on candidate 3 in the setup of Har (a broken `npm ci` download; Station #131).

Not in the test: MELPe voice (not installed), the first message after a restart, payload modes other than 600S, 75S, 75L and 1200S. Har's radio has no TX read.

Proof on Saga: `~/.local/share/marscom-proofs/candidate-3-20261227/` and the tree `~/mARScom/t6-1227d` (`summary.txt`, `t6.log`, `t1-saga.log`). The logs can hold station values: never publish them.

## 3. Open, and where

| Item | Where | State |
|---|---|---|
| Run records | Harness #31 `feat/run-record-1227` head `55c1605` | Replaces the cloud session's #29. Alex: "Put in next version". Corrected after a review: it never opens a recording. Needs his "agreed" line, because it changes MENU files. Not merged |
| Parts that follow #31 | Contracts #19, Station #129, Index #82 | #82 conflicts and has old pins: do not merge it, make new pins. The results repository `/opt/repos/mARScom-results.git` does not exist: create it on Saga at the merge |
| T6 starts the transmit services after a restart | Harness #32 `fix/start-keyers-1227` head `ce850b6`, closes #30 | **Withheld**: it checks the dummy load of Har only. Add a check of the load for Gangleri before you ask Alex for the "agreed" line. Not tried on a station: `sudo -n systemctl start` there, and a setup while they are stopped |
| Installation on a clean computer | Munin `~/marscom-tests-1226/clean-install` | Stopped on Alex's word at stage 4 of 10. No result: neither pass nor fault. Continue: new layer on `vm/channel.qcow2` (`qemu-img create -f qcow2 -b channel.qcow2 -F qcow2 vm/run2.qcow2`), `python3 tools/vm.py start vm/run2.qcow2`, then jobs `a2` to `a7`. The procedure is `docs/installation-needs.md` section 7. Not yet made: the job for `test_install_fresh.sh` (needs sudo without a password) and the offline sources. The worktree `clean-install-1227` is empty of changes. Row D14 is out of date: `libsndfile1` is in the installer's list and on a clean Mint |
| Installer: a broken download leaves no station | Station #131 | For candidate 4. Not started |
| Installer alone, no terminal | Station #114, #5; roadmap items 9, 10, 13 | A member cannot set up a station without a terminal today. The transmit services are installed and not enabled, by design: the setup tool must enable them, after the dummy load question |
| **ARS adapter** | `docs/service-modules.md` section 3.3; Apps #43 | Alex: add it to the design with the encryption module, build it in **candidate 5**. He sees the list of ARS forms before step 7 of the design |
| Call signs with digits in ACP 126 | Apps #42 `fix/acp126-call-digits-1227` head `063f8f2` | Step 2 of the design. Examine it before the merge |
| Message rules for each service | Apps #38, Network #19, Station #104, Contracts #16 | Drafts, to be used again for the service modules |
| Removal of second copies of T6 files | Station #106, Web #32, Audit #16 | Drafts. Compare again before the removal |
| Harness list of test obligations | Harness #24 | Draft of a cloud session |
| JITC scan test on a station (e19) | `scripts/test-menu.sh e19` | Built, never run on a station |
| Smaller issues | Station #120, #121; Modem #89; Web #36; index #67 (EMCON, rollback and lost answer cases) | Open |

**Candidate 4, when Alex ends the standby:** ask him for the "agreed" line of Harness #31, and of #32 after its load check is added; merge with their parts; add the installer corrections; then new pins. Order, never in parallel: failed checks pass, freeze, T0, T1, the two setups, T6.

## 4. How a candidate is made and tested

1. Merge the repo PRs. Update `/opt/repos/<repo>.git` main: the station setups take their sources and the version list from there.
2. In an index worktree change `station-pins.txt`, the epoch in `station-tree.py`, and rows in `station-files.txt` for each new file.
3. Munin, `~/marscom-tests-1226/pins-c3` is the pattern: `assemble.sh b1` and `b2`, `receipt.py` for both (they must be equal), copy the receipt to `station-candidate.json`, `check-candidate.py`, `test-candidate.py`, `checks.sh`, then `t0.sh`. Munin has no tmux: use `setsid nohup`.
4. Merge the pins. Assemble on Saga with `prepare-suite.sh`, `npm ci` in `apps/gale-web`, copy the T0 record. `~/mARScom/t6-1227d` holds the scripts `env.sh`, `t1.sh`, `fresh.sh`, `t6.sh` and the wait scripts. Run them in tmux `-L t6d`, session `run`, which has a `keep` window.
5. T6 refuses to start when the stations are not installed at the index pins: run `fresh.sh` first.
6. After a restart of Gangleri, start `gale-key-approver`, `gale-key` and `gale-appa-tx` before the setup. Check that both stations take the time from the radio Pi.
7. Before T6, give Alex the live view link. The address is in `~/mARScom/t6-1227d/view.sock.txt`; it needs an SSH tunnel to port 4190.

## 5. Computers

- Saga: candidate trees `t6-1227`, `-b`, `-c`, `-d`. Tmux `-L t6` (old view), `-L t6c` (the live view that Alex uses), `-L t6d`.
- Munin: nothing of ours runs. `~/marscom-tests-1226` uses 69 GB and 25 GB are free. When our tests are finished: `./fleet x86 set x86-munin --slots 4` in `/home/rayven/greybeard-pi-cluster`.
- Gangleri and Har: candidate 3 is installed. ALE answers and automatic sending are off. Alex has a DVD drive in Gangleri and uses that computer. Ask before you use it.
- The first setup after a restart of Gangleri needs about 10 minutes more, for the list of the record files.

**Can be removed after candidate 4:** worktrees `*-1226` and `*-1227` whose work is merged, trees `t6-1227`, `-b`, `-c`, and the old folders in `~/marscom-tests-1226` on Munin, but not `clean-install`. Nothing is deleted yet.

**Changed outside the repos:** one row for `tools/jitc_scan.py` in the private maps of both stations; the display name ARS and the expected units of the idle CPU notice in the approved station files. The old copies are beside them.

## 6. Sessions

- Started by this session and still working: none, except the successor.
- `marscom-reorg-session`: landed the agent profiles (workspace #110, main `3ce69d2`) and dispatch #66 (main `4a64ec6`) on Alex's word to it. Finished; Munin is released. It has this handoff as information only.
- **Mailbox with Codi, Alex's assurance agent: `Alex-Pennington/cc-dispatch-work` issue #67** (private). Alex agreed to it in the dialog and said "monitor the mailbox". Look at it every 2 minutes with a background command that ends at a new comment, and answer questions about the state. It gives no work: each task, merge, test, station step or approval that it asks for goes to Alex in the dialog. The last comment that was read is 8125053656. Form of a report: Done, Working, Needs Alex. No station values or raw logs there.
- A cloud session wrote Harness #29, Station #129, Contracts #19 and Index #82.

## 7. Rulings of Alex in this task, all in force

- No GitHub CI. Actions stay off.
- **Never hash or open recordings.** Checking their content is not part of any test, so do not speak of it in reports.
- The harness and T6 are never weakened. Only Alex changes what a step proves.
- One coordinator for the test queue. Workers run only the checks of their change. Report the active workers before you start more.
- Gangleri and Har are for station acceptance. The lab is one pool for all else.
- Radios: into the dummy loads at 5 W, no further word needed. An antenna, more power, the Radioberry and the tuner in the RF path need his word.
- First message "on air": on the bench, with changed words. The person selects disk encryption, on by default.
- Decide small reversible things yourself. Real choices go in the question dialog, in short Simplified Technical English. **Look for existing work before you ask.**
- The software names no law. Encryption is set in the service file by the setup tool.

His memory files for this project hold the exact words.
