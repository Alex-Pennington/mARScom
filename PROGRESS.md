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

## 2026-12-22

Session: pool job marscom-rehearse-sis (worker).

**Changed:** nothing in the release. This entry records a test run for mARScom-audit issue 8.

**Verified:** `test_rehearse_sis.py` passes 6 of 6 on the assembled suite, with no skips. This includes test_2 and test_4, whose confirm dialog reports `"id": False` as asserted. Exit status 0, 22.4 s. The real core, controller and gale-key ran against the fake radio and PTT line.

Inputs:

- assembled station `cb41ec7656a91134225d42baf49a77d37c6068c6`
- assembled core `d515438f4d93c27f4118887d6ce7bd8d2c626d80`
- mARScom-station `eba03e7939d728743445ab71b3e2110d23060ec0`
- mARScom-audit `673f48a826bb6ffe56b5b4e55ecbc55b6d737f58`

Commands, with `W` a scratch directory, `TMPDIR=$W/t` and `GALE_REHEARSE_BUILD=$W/build`:

```sh
bash prepare-suite.sh $W/suite $W/bases/greybeard-ale-public $W/bases/phoenix_nest_mars
cd $W/suite/station
GALE_JOBS=2 nice -n 19 bash scripts/rehearse_sis.sh --core-repo ../station-core/P --core-ref marscom-release --build-only
GALE_REHEARSE_CORE=$W/build/appliance-core GALE_M110A_TX_FILE=$W/build/m110a_tx_file python3 -I tests/test_rehearse_sis.py -v
```

`systemctl --user list-units --all 'gale-rehearse*'` lists no unit after the run.

**Next:** the session that triages the audit issues decides whether to close mARScom-audit issue 8. No follow-ups filed.
