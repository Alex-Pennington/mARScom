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
