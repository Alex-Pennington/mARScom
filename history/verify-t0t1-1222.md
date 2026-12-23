# T0/T1 verification of the 1222 candidates (pool job marscom-t0t1-1222)

Dispatched by tyr-marscom-audit-1222-e3d7, 2026-12-22. Each candidate was built fresh from source in its own directory under the job clone, with TMPDIR inside it. No radio, no deploy, no `--stations` legs.

## Round 1: whole T0 and T1, all five candidates

Candidates: base accd1f2, a1 19dda4f, a2 0c30cc2, a3 50fa73c, a4 2c21709.

For every candidate, `prepare-suite.sh`, `plan t0 t1` and `preflight t0 t1` exited 0. `run t0 t1 --unit-workers 1` exited 1, with the load guard on. The results were identical on all five, so no fix fails a case that passes on base.

- T0: 29 pass, 3 fail, 1 skip (lint: gale-web has no eslint config).
  - `unit tests: vitest` fails in tuner.test.ts, "TUNER against the sim tuner" and "TUNER per-channel antennas (contract_rev 3)". `stub e2e: playwright` has 4 failed and 162 passed, all failures in e2e/w3-tuner.spec.ts (:39 :66 :90 :99). Both fail with `socket path too long for AF_UNIX`. The clone path is 65 bytes, so this comes from the workspace, not the code.
  - `service names` (tests/test_no_service_names.py) fails with `['tools/eng_direct.py: 3, baseline 0'] != [] : code names a service outside a table`. This is a real failure and is present on base.
- T1: 6 pass (110d-channel, 110d-wid-0-poor, appendix-a-transmit-loopback, build, power, tuner-primitive) and 1 fail.
  - `station-tables` read gangleri, then reported `FAIL har: its tables could not be read (har: tables not read (exit 255: Host key verification failed.)) and no earlier copy is kept`. The harness classed it as a harness fault, and the retry failed the same way. Whole T1 ends at this check.

## Round 2: targeted rerun, base only

The coordinator asked for this rerun on 2026-12-23. Alex stopped it during a1, so a1 to a4 were not rerun.

- Workspace: `<clone>/b`, the shortest path available. The socket path still comes to 110 bytes, because `e2e/tuner-sim.ts` fixes its scratch at `<repo>/.tmp` and TMPDIR does not move it. As a result t0:unit-tests and t0:stub-e2e fail again with the same error.
- PASS: unit:5066, unit:controller-layers, unit:rx, unit:core-services, unit:harness, t1:appa-tx, t1:wid0-poor, t1:110d-channel, t1:110d-full (10267 s), t1:power, t1:tuner.
- FAIL unit:radio: tests/test_slot_boundaries.py `test_week_rollover` expects the real scratch path (`$CLAUDE_JOB_DIR/tmp/...`) but gets the harness's `/proc/<pid>/fd/3/...` alias. This looks like an artifact of the scratch alias.
- Ten stand cases fail or fault in about 25 s, each phase in 0 s: pair and aqc are harness faults; stand, groundzero, wwv-clock, standing-routing, emcon, frontend, lqa and idle-cpu are fails. pair and aqc report `driver error: port(s) [4101] already in use: stop what holds them, or give --use-running`. Another uid-1000 session holds 127.0.0.1:4101, and it was left alone.
- FAIL t1:payload-modes: `FAIL T1 round trip (e2e-roundtrip)`. Its log line names a station-tables.log.

## Inputs supplied

- Base clones of greybeard-ale-public (76d5c2b9) and phoenix_nest_mars (f1e2d402) were taken from saga, each with a local branch at its pin.
- Preflight asked for phoenix_nest_mars at 84aa5dd3 in `~/phoenix_nest_mars`. That directory was absent, so it was cloned from saga, and the commit was already present.
