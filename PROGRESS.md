# Progress

## 2026-12-22

Session: pool job web-marscom-main-1222-7008 (status review, read-only).

**What changed.** Add this `PROGRESS.md`. No code or index changes. Review the project status
from the index (README, PHASE51, PI-MODEM, STATIONS, PRIORITIES) and the live trackers
(mARScom issues, mARScom-network#6, mARScom-modem#2 roadmap and #32).

**Verified.**
- `python3 check-issues.py`: exit 0. All 93 inherited issues (P0 7, P1 36, P2 35, P3 15) match the register.

**Findings.**
- The README and the `PHASE47`–`PHASE51` headlines say Network #6 "remains open". It was closed
  2026-12-20 on the original ACP127-O inbox criterion (128/128 batch p95 checks passed). Broader
  release qualification still reports FAIL on status and ACK, and priority P is checked separately.
  The README headline is stale.

**Next.**
- 110 conformance (mARScom-modem#2): the M3 full-length pass is queued on pin `integration/full-110-61`
  (1,436 tasks, about 123 compute hours). M4/M5 stage-8 on-air hours and the M6 summary (mARScom#18) follow.
- Receive-chain audit (mARScom#10) and its proposed P0 children #11–#14; P1 #15, #16.
- Suite sync before stations move (mARScom#1); e17 on-air test (mARScom#3).
- Modem #32 (x86 vs ARM64 repeatability) stays open; records stay x86.
- Refresh the README Network #6 line to reflect the closure.
