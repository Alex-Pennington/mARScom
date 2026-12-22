# PROGRESS

## 2026-12-20 tyr-lead-ale-public-orchestrator-1220-0937

**What changed**
- mARScom-station main 3326819: e17 forensic metadata. Radio telemetry is captured on TX and RX, and the modem metadata is kept. Not deployed yet.
- mARScom-modem `conf/runner` ee3b5c3, merged by Codex: low-memory runner (#26), stepped known-bad (#27), resumable batch runner (#28).
- Modem integration pins pushed: `integration/full-110-52` 0b815b7, `-55` 740c967 (scipy-free, the Pi pin) and `-56` a5ab69c (adds #30, App C ±75 Hz).
- Fix branches pushed: `fix/m110a-gate-speed`, `conf/runner-no-scipy`, `fix/appc-doppler-shift` and `fix/m110a-150l-mode` (in progress). `fix/m110a-4800-fading` is in progress.
- Issues filed on mARScom-modem: #29, #30, #31, #32, #33, #34, #35.
- greybeard-pi-cluster PR #1 and PR #20 merged. Pi peak 5/5 verified, primary 274/274 accepted, soak running.
- Gangleri runs the full-length shakedown pass on 0b815b7 under `~/conf-run`, with station services stopped and status bars on tty1. Records self-push to `conformance/full-records`.
- This file and `docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1220-0937-handoff.md` are on branch `handoff/tyr-lead-1220`.

**Verified**
- Pin 56: build 10/10, conformance 62 tests OK. #30: all six shift and sweep rows pass with 0 errors at seed 1.
- No-scipy runner: 94 tests OK; selfcheck OK on x86 and on physical ARM64.
- #21 600 s table: all 12 completed runs pass.
- `110D-D-static-3k-wid2L` gives 912 errors on x86, the same as on the Pi (#35).

**Handoff**
- Successor: tyr-lead-ale-public-orchestrator-1220-2203.
- Brief: `docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1220-0937-handoff.md`.
- Ack: "ack docs/briefs/2026-12-20-tyr-lead-ale-public-orchestrator-1220-0937-handoff.md — first step: read #31/#33/#34/#35 status and the fix branches, check Gangleri conf-run status, then dispatch fresh workers (#35 first, from integration/full-110-56)."
- Workers redirected: the #31/#33 subagent and the #34 subagent. Both post their status on their issues.

**Next**
- Owned by the successor; see the brief's section 7.

## 2026-12-22 tyr-lead-ale-public-orchestrator-1220-2203

**What changed**
- mARScom-modem: pin `integration/full-110-60` holds the fixes for #31, #33, #34, #35, #39, #40, #42, #46 and #47. The PRs for them stay open.
- Full pass at that pin, on the x86 cluster: 87 of 182 receipts, 81 pass and 6 fail, then stopped on a memory limit. Failures: #34 and #47 (live path), #54, #55, #56. The live 300L and 150L rows also fail in short runs (#33).
- `fix/m110d-wid0-tail` holds a fix for #56, proven on short runs only.
- greybeard-pi-cluster PR #35 (serial limits from address space) is merged and superseded by the split below. It is not queued.
- Alex rules that no task may be projected over one hour. The split of the workload into segments is in progress on `workload/modem-110-full-x86-split`.

**Verified**
- `python3 -I test_job.py`, `test_verify_full.py`, `test_full_task.py`, `test_rows.py` in the PR #35 workload: 12, 10, 3 and 2 tests, all exit 0.
- Not verified by this session: the #54, #55, #56 and live fading branches, and the split branch.

**Sessions started**
- tyr-lead-ale-public-orchestrator-1222-1119, job bec16469, running: the successor. Stop with `claude stop bec16469`.
- Three subagents still run inside this session: #54/#55, live fading, split. They have no job id and end with this session. Each commits its work, keeps a report file and reports to the successor.

**Tokens** (weekly-tokens.py from 2026-12-20T22:03Z; total tokens, cache reads included as the script counts them)
- This session: 496 requests, 105,499,296 tokens, peak context 366,684, 2 compactions.
- Workers, as requests / tokens / peak / compactions:
  - Block-incremental MMSE for #47: 180 / 36,689,255 / 366,979 / 1
  - Adversarial review of roadmap: 17 / 879,054 / 61,420 / 0
  - Live-stream receive path: 90 / 12,793,980 / 202,061 / 0
  - m110_lan stream fading: 222 / 47,692,776 / 334,829 / 0
  - Workload to 182 tasks: 159 / 35,763,089 / 316,715 / 0
  - Workload draft PR: 79 / 13,356,726 / 246,401 / 0
  - App D stream environment: 62 / 4,104,702 / 96,095 / 0
  - WID0 tail #56: 49 / 5,083,973 / 143,557 / 0
  - App D 120 s cut: 105 / 21,116,275 / 277,175 / 0
  - Review of m110_lan fading: 52 / 5,797,465 / 157,531 / 0
  - #31/#33: 36 / 2,554,401 / 88,395 / 0
  - Review of App D stream: 53 / 5,895,306 / 150,743 / 0
  - Live serial fading #34/#47: 66 / 11,780,186 / 245,810 / 0 (running)
  - Split workload: 31 / 4,735,353 / 211,727 / 0 (running)
  - Advisory gates: 82 / 6,393,018 / 112,859 / 0
  - On-air duration clause: 26 / 1,712,724 / 82,184 / 0
  - #34 full-length and twins: 38 / 1,563,274 / 55,800 / 0
  - Review of #47: 80 / 12,181,356 / 218,983 / 0
  - #54 and #55: 94 / 16,852,248 / 275,499 / 0 (running)
  - #35 WID2 tail: 59 / 5,419,153 / 123,103 / 0

**Handoff**
- Successor: tyr-lead-ale-public-orchestrator-1222-1119.
- Brief: `docs/briefs/2026-12-22-tyr-lead-ale-public-orchestrator-1220-2203-handoff.md`.
- Ack: "First step: audit workload/modem-110-full-x86-split, then open its PR and send the pins to tyr-pi-cluster-saga-1222-0928."

**Next**
- Owned by the successor; see the brief's section 7.
