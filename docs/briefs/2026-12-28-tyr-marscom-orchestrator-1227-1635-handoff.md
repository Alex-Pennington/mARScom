# Handoff: tyr-marscom-orchestrator-1227-1635 to its successor, 2026-12-28

This repository is public. Keep station values, calls, frequencies, raw logs and credentials out of it and out of the mailbox.

## 1. Task as launched

> Coordinate the mARScom suite through ROADMAP.md, step 2 of 5; the work is on standby on Alex's word, so read the brief and mailbox issue 67 of cc-dispatch-work, report your readiness there (session name, host, sha256 of ~/.claude/agents/tyr.md), monitor it, and wait for Alex before you start anything.

Launch brief: branch `handoff/1227-tyr-marscom`, `docs/briefs/2026-12-27-tyr-marscom-orchestrator-1226-2117-handoff.md`.

Later orders of Alex in this session:
- "resume 5" and `/goal caNDIDATE 5`. Candidate 5 is complete (section 2).
- `/loop 15m status` (2026-12-28, replaces the 10-minute one). It still applies. CronCreate was not available here, so a background `sleep 900` starts each report, and you arm it again each time. Write Simplified Technical English, short, and end on a statement.

## 2. Done and merged

- **Candidate 5 passed on one exact freeze, 2026-12-28.** Index `58bfa7531e51d81066d930c0030455fea00fda30` (mARScom PR 91, merge `7cd3764`), assembled commit `9acbabf49d0a4e81e749350b0cecab24e98a0c47`. T0 passed (32 checks, 1 skip), T1 passed, both setups passed, T6 passed with 27 of 27 steps. It is installed on Gangleri and Har.
- Run records, all with `run_record.py verify` exit 0 on 2026-12-28 before 12:22 UTC: T0 `8276ed65dc7a4b3289850b34d2f4f336`, T1 `d17b26b696df49aa859569d4e942719a`, T6 `5242a8489fd3418f97e1a68db6834eae`.
- What it holds: ARS message forms, ARS encryption with the published all-zero key (off in the shipped file), the TX indicator, and the RLSU listen correction (Link issue 22, PR 23). Also Apps 48, Web 43, Harness 36, Audit 17, Station 140, and mARScom 88 and 89 (earlier freezes).
- Roadmap entry for candidate 5: mARScom PR 92, merge `870ebe5`. Item 2.8 stays open for the module loader. Item 2.15 reads "Update the brief and the proofs page."
- Harness PR 37, merge `c454abe`: the first-send step reads the message core from the station user's manager. **Harness main is one repair ahead of the candidate 5 pin.** The other suite mains checked at 12:23 UTC (station, apps, web, link, audit, contracts, network) equal their pins. Modem main has other people's work that is not in candidate 5; the modem pin is `b2d7097`.
- Proofs: Saga `~/.local/share/marscom-proofs/candidate-5-20261228/`, and the NAS share uror, `marscom/proofs/candidate-5-20261228.tgz` and `candidate-5-earlier-freezes.tgz`. They are private.

## 3. Open, and where

No branch of this session has unmerged work, except the branch of this brief. No worker, Codex job or offload job runs.

- **Roadmap 2.3, first message with fewer than 10 keys.** Tried on Gangleri on 2026-12-28 with one restart. The step stopped with exit 2, 0 key presses and no message sent. Cause and repair: Harness PR 37. The live step with the repair is not proven: the test menu refuses files that are not the exact release, so it needs the next candidate and new setups. The test accepts `unacked`, so put the exact message read at the other station beside the key count (asked by Codi, agreed, adds no gate). The step needs an active `gale-kiosk` unit, and Har has none, so it can run only on Gangleri as written. After a restart, `gale-key-approver`, `gale-key` and `gale-appa-tx` stay off until someone starts them, and the step must start less than 300 seconds after the boot.
- **Roadmap 2.8, module loader.** Its own milestone, not started: the program loads a module from outside its source, and MARS messages stay the same byte for byte.
- **Roadmap 2.9 (mARScom #65), 2.10, 2.14.** The guided setup tool is not complete. Install runs in a Linux Mint 22.3 virtual machine passed on 2026-12-27, before candidate 5. Nothing was done on the computer of a tester. Keep this evidence separate from the offline USB acceptance (#68, #69).
- **Link #24.** Detection of BW0 calls at -9 dB and -6 dB does not meet MIL-STD-188-141B table C-II. Older than candidate 5. A correction can reach the modem side, which is out of scope.
- **Not in the tests of candidate 5:** ARS encrypted text on the air, the picture of the TX indicator on a station screen (its source was read on the fourth freeze), MELPe voice, the first message after a restart, and payload modes other than 600S, 75S, 75L and 1200S.
- **Other open issues, not started:** Harness #32, Station #137, Apps #47, Apps #49 (before its first setup the core serves one client at a time; do not keep a reader on a station during a setup or T6), Network #22.
- **Not authorized:** Stage 8 (ROADMAP step 4).
- mARScom PR 90 ("Index the new child repository mARScom-agents", branch `claude/sleepy-newton-y67vcd`) is open. This session did not open it. The main checkout stands on that branch; leave it.
- **Leftovers on Saga:** `/home/rayven/mARScom/t6-1228` is the tree of T1 and T6 and holds `env.sh`, `t1.sh`, `fresh.sh`, `t6.sh`, `view.sh`. `verify` of the T6 run there now gives 130 of 132, because the 2.3 attempt rewrote two `local/prekey/*/prev.json` files; the stored proofs have the originals. A live view of the finished T6 still runs in tmux `-L t6f`, window `view`. Many older worktrees in this repo are from earlier sessions.
- **Leftovers on Munin:** `/scratch/marscom-c5/pins-c5` (the T0 tree, with `assemble.sh`, `checks.sh`, `t0.sh`, `receipt.py`, `stale.py`), `/scratch/marscom-c5/listen` (measurements for Link 23 and 24), `/scratch/marscom-c5/bases`, `~/marscom-tests-c5`, `~/marscom-tests-1226/clean-install` (13 GB, the virtual machine) and `~/marscom-tests-1226/pins-c3`.

**Order for a candidate, never in parallel:** pins on a branch from main, assemble twice with equal receipts, candidate checks, T0 on Munin, T1 on Saga, merge the pins PR and push the index main to `/opt/repos/mARScom.git`, both setups, check that `messages.module` is `ars` on both stations, T6. Send Alex the live link when T6 starts. After each merge, push the main of that repo to `/opt/repos/<repo>.git`.

## 4. Live sessions this session started

None.

## 5. Peer sessions on the same problem, and what each fixed since this session launched

None works on candidate 5. For information:
- Codi (Codex) writes in the mailbox, issue 67 of `Alex-Pennington/cc-dispatch-work`. It gives checkpoints and no work.
- `skuld-cluster-window` (before: `tyr-cluster-window`) asked at about 13:20 UTC why marscom.app answers 401 to the cluster feed since 12:27 UTC. Answered: this session changed neither the site nor the token. It owns that matter.
- A session "Tyr-Modem" has modem PR 90 and 91 open, according to Codi. This session does not own their review or merge.

## 6. Alex's rulings in this task

Each also stands in the auto-memory of this project.

- **Candidate 5 scope** (dialog): "choose 1. Get Candidate 5 into operators' hands with ARS forms, the public key and the TX indicator. Then tackle the external module loader as its own bounded milestone, with byte-for-byte MARS compatibility. Keep roadmap 2.8 open until that loader is proven. We don't need to delay a working release for extensibility that neither current service needs." In code: mARScom PR 91; loader: no issue known to this session, ROADMAP 2.8.
- **ARS key:** "2, known key is published in the repo." **ARS forms:** "Yes, this list (Recommended)": ACP 126/127 with amateur calls, files, chat, QSL receipt, service messages, free text, plain text. MARS report forms, 16L and `UNCLAS FOUO` stay in the MARS module. In candidate 5.
- **TX indicator:** "The order is enough". It shows the order to key. In candidate 5.
- **Test change for ARS free text:** "Agree to both (Recommended)". Harness PR 36.
- **Standards:** "STANAG questions are ansered from the standars document, only when the standard is ambiguious or offers options do we need to make a desicion about protocals and methods". Link #24 carries the case at hand.
- **Modem core:** "If you have found a problem in the modem core, let me know, cuz that's out of your scope." No issue; none was found.
- **x86 cluster and pool:** "it out of you scopep hands off". Tests on Munin in `/scratch/marscom-c5` may go on.
- **Stations:** "the stations are yours in perpituity until recended, dummy loads on, transmission autority granted until recended".
- **First message test (dialog, 2026-12-28):** the option "Gangleri now (Recommended)", with "1, and also we removed that password". Neither station needs a typed disk password. Har's disk names a key file; Har was not restarted to prove it. The attempt is in section 3.
- **Storage:** "is saga getting full also. use uror!" and "cleanupi the finished wortk on saga also".

Rules of work that came from faults in this session: give every measurement on Munin a hard memory limit (`systemd-run --user --scope -p MemoryMax=6G -p MemorySwapMax=0`, few processes), because one worker without a limit used all its memory. Never go around the exact-release check of the test menu.

## 7. First steps

1. Reply `ack <brief path>` to `tyr-marscom-orchestrator-1227-1635` with your first step.
2. Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md` in full.
3. There is no live session to take over (section 4).
4. Post your readiness in mailbox issue 67 of cc-dispatch-work (session name, host, sha256 of `~/.claude/agents/tyr.md`), and watch it. The last comment from Codi that this session answered is `8150310114`.
5. Start the 15-minute status for Alex.
6. Next work on the roadmap: step 2 items that need no Alex and no station, in the order of ROADMAP.md, inside the scope of this repo. The next candidate must carry Harness `c454abe`, and then the 2.3 step runs on Gangleri with Alex present. Stage 8 waits for his word.
