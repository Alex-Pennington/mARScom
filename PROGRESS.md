# Progress

## 2026-12-23 · marscom-t0t1-1222

**Changed.** Add `history/verify-t0t1-1222.md`, which records the T0 and T1 verification of the five 1222 candidates. No harness, checker, receipt or index branch is changed.

**Verified.** Each candidate was checked out and run with these commands:

- `bash prepare-suite.sh <dir> <greybeard clone> <phoenix clone>`
- `bash suite-harness.sh <dir> plan t0 t1`
- `bash suite-harness.sh <dir> preflight t0 t1`
- `bash suite-harness.sh <dir> run t0 t1 --unit-workers 1`

Prepare, plan and preflight exit 0 on all five. Run exits 1 on all five. Every candidate gives the same result:

- T0: 29 pass, 3 fail (vitest, stub e2e, service names), 1 skip.
- T1: 6 pass, 1 fail (station-tables, because the har host key is unknown).

No fix candidate regresses against base.

A targeted rerun of base used `run <6 units, 17 T1 cases, t0:unit-tests, t0:stub-e2e> --unit-workers 1` and exits 1:

- 11 targets pass.
- unit:radio fails on the scratch alias.
- Ten stand cases fail because port 4101 is in use.
- payload-modes fails.
- The tuner checks fail because the socket path is 110 bytes.

Alex stopped the rerun during a1.

**Next.**

- Rerun a1 to a4 on the targeted set once port 4101 is free.
- Look into `tools/eng_direct.py` naming services outside a table, which fails on base.
- Shorten the tuner-sim socket path, or let it be overridden, so the tuner checks can run in a deep workspace.
- Add har's host key on Saga so whole T1 can finish.

No issues are filed: the brief forbids changing GitHub issues.
