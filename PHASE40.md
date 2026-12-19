# Phase 40 · SQLite statement reuse

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/91ce1c5c16eb51d78ba35c07b694fa97cc2cbddd/phase40) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50504016387) · [Coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**Qualification failed. Keep Network #6 open.** Statement reuse halved typical handler CPU time. It did not resolve individual spikes. The primary direct comparison had four exceedances, up from [three in Phase 39](PHASE39.md). Keep the deployed pair and CPU defaults unchanged. The bench retains e17 and T6.

[Apps](https://github.com/Alex-Pennington/mARScom-apps/commit/7c7c1b05f404401d91ea33097645703f04dd8446) and [Network](https://github.com/Alex-Pennington/mARScom-network/commit/7934ce81e04bf40a27b383a62027a06577464a55) now reuse per-connection reads for part requests, BBS settings and activity, duty, current net and schedules. Every call still reads the database under the existing locks. Scope exit resets the cursor and clears bindings. Shutdown finalizes the statements before closing SQLite. WAL policy, durability, request semantics and thresholds are unchanged.

## Release measurements

Every row uses fresh sockets under two unpaced writers. The first two rows cover three hosts. The next two alternate server binaries locally with the same direct client. The last two alternate CPU placement using the new server and direct client. Each comparison has a separate measurement window.

| Experiment | Calls above 1.946039 ms | Peak ms | Batch checks passed |
|---|---:|---:|---:|
| Original client | 8 / 4,800 | 3.859 | 286 / 288 |
| Direct client | 4 / 4,800 | 36.270 | 287 / 288 |
| Previous server | 4 / 1,600 | 3.341 | 94 / 96 |
| Statement reuse | 14 / 1,600 | 12.493 | 96 / 96 |
| Foreground CPUs 2,3 | 11 / 1,600 | 8.264 | 94 / 96 |
| Foreground CPUs 2,3,4 | 16 / 1,600 | 5.539 | 94 / 96 |

All 6,400 hosted calls passed. The primary local direct misses occurred at batch/trial 1/27, 2/48, 6/38 and 16/87. Direct frame ACK p95 reached 27.878 ms against 27.851 ms. The original client missed enqueue and status p95. The previous server missed two priority P enqueue checks in the crossover. The wider placement missed inbox and status p95. Its two-CPU counterpart missed inbox and ACK. No placement change is justified.

## What changed

In the server crossover, median diagnostic handler CPU fell from 136.19 to 64.54 µs. Median prepare time fell from 62.42 µs to zero. All 14,400 warmed candidate diagnostic requests ran ten SQLite steps with no explicit prepares. The previous build ran six prepares per call. The median of release batch medians fell from 0.245 to 0.163 ms. Writer throughput during foreground work was 2,731 and 2,745 MiB/s respectively. The two slowest reuse calls in this crossover were the first requests of batches 1 and 9. Neither the median improvement nor the higher count of slow requests establishes the cause of any individual spike.

The primary local direct diagnostic run had six slow calls. Three spent the largest interval in the handler, two before accept and one decoding and closing. In batch 11 trial 25 the usage queries spent 5.044 ms in SQLite steps and the handler recorded 2.096 ms of runnable wait. These intervals overlap. The next trial spent 2.484 ms in the status head SQLite steps. The diagnostic replica runs separately, so these observations cannot explain the 36.270 ms release outlier. Next measure per-query step and scheduler intervals on the same slow requests, including the first request after startup. Keep raw SQL and operator data out of traces.

## Verification

All 418 outcomes matched across 17 profiles. Status p95 measured 0.387 ms. Priority O inbox p95 was the sole replay review at 21.855 ms against 20.820 ms. All 73 native tests, three standalone Network suites, nine audit tests, layer and API checks, 47 guide pages, controller, scanner and SIS passed. A live loopback test confirmed that concurrent readers see committed changes, stations stay isolated and both usage counters expire without intervening writes.

All five simulated browser cases passed on rerun. The first protected-traffic attempt reached Send again before the selected message was ready. The [browser test](https://github.com/Alex-Pennington/mARScom-web/commit/d1c2c4d912e22d0385d936e5a357c2976947c0a7) now checks the sender and message ID before clicking. Confirmation, delivery and controller refusal assertions remain in place.

Run `bash verify-phase40.sh release40` from the index in a fresh destination. Ordinary CI checks archive integrity and reports qualification separately. PHASE40_FULL=1 adds live software suites. PHASE40_CANDIDATE=1 enforces replay, the primary direct arm, the reuse arm and both placement arms. PHASE40_STRICT=1 also enforces the current original client. Both qualification modes exit 1.
