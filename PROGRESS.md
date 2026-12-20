# PROGRESS

## 2026-12-20 tyr-lead-ale-public-orchestrator-1219-1055

**What changed**
- mARScom-station main took three merges.
  - e17 resolves modem binaries on Har's layout.
  - Fresh deploys move a station between sibling assembled pairs on the same base (#4).
  - e17 records m110a_rx decode detail.
  - e17 holds one engineering take-over per station for the whole soak, with the 60-minute ceiling lifted for that held session only.
- Index main pins station eba03e7 (pair cb41ec76, core d515438f), and both stations run it.
- The full e17 round ran 99 modes both ways: Har→Gangleri 74/99 exact, Gangleri→Har 49/99.
- mARScom-modem conformance plan (mARScom-modem#2): tables (PR #13), simulator check (PR #14), runner (PR #17), a 1 GB streaming runner (branch conf/lowmem), the appc_rx turbo equaliser (PR #23), and the m110a_rx fade end-rule fix (PR #25). All wait on Alex or Codex to merge.
- greybeard-pi-cluster workload handoff: PR #1, `workloads/mars-suite/modem-110-short/`.
- This file and `docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1219-1055-handoff.md` (the brief and its close record) are on branch handoff/tyr-lead-1219.

**Verified**
- `python3 -I check-candidate.py` and `python3 -I test-candidate.py` on the eba03e7 assembly: PASS, paired release, seven negative cases.
- In the assembled release, `python3 -I -m unittest discover -s tests -p 'test_eng_*.py'` ran 213, OK, and `-p 'test_test_menu.py'` ran 203, OK.
- `bash scripts/test-menu.sh steps fresh-gangleri fresh-har` gave exit 0 on both, each "moved from sibling pair".
- Modem re-audits:
  - `CONF_BUILD=build python3 -I tests/test_conformance_runner.py` ran 23 (later 31), OK.
  - `conformance/run_table.py --precheck zero --rows '110?-C-*'` gave 26 pass, 0 fail, 2 gap.
  - `appc_test` gave 0 failures.
  - `run_line.py 110B-C-6400VL-poor --seconds 600 --chan-seed 2` gave PASS, 0/3,840,000.
  - `ctest -R rx_end_fade` passed.
- `git log origin/handoff/tyr-lead-1219..HEAD` is empty, so the brief is pushed.

**Next**
- The successor tyr-lead-ale-public-orchestrator-1220-0937 owns the station lock and mARScom-modem#2.
- Open issues:
  - mARScom-modem #16 (PR #23 at 30/30 on 600 s runs) and #21 (fix/m110a-poor-eq).
  - mARScom-modem #22, #18, #19, #20 and #24.
  - mARScom-station #41 and #42.
- Still to choose: the large-memory host for full-length conformance lines.

**Sessions started today**
- In-process subagents, all finished: the turbo rounds 1–5, the m110a fade-end worker, the m110a poor-channel worker, the 1 GB runner worker, the Step 1–3 workers, the appc two-path diagnosis worker, and the e17 held-session worker. They have no job id, so there is nothing to stop.
- tyr-lead-ale-public-orchestrator-1220-0937, job 6a22f1f3: running; it is the successor and owns the work. Stop it with `claude stop 6a22f1f3`, only on Alex's word.

**Tokens** (`weekly-tokens.py 2026-12-19T10:55`; the script exited 1 but wrote its JSON)
- Session: 472 reqs, 101,878,793 tok, peak 365,531, 1 compaction.
- Workers: 18 rows, 15–158 reqs each, 0.5M–21.7M tok each, peak 37,606–284,933, 0 compactions.
