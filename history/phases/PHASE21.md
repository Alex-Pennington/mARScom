# Phase 21 · Bounded workers and message lookup

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Measurements](https://github.com/Alex-Pennington/mARScom-audit/tree/4357300cc073186880d064c7c202091aa62af3ae/phase21) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50391118997)

Deploy [Apps 57dc96c](https://github.com/Alex-Pennington/mARScom-apps/commit/57dc96c5b4c7790b528807dbe74f01e91e52e878) and [Network c7ad5b7](https://github.com/Alex-Pennington/mARScom-network/commit/c7ad5b77406a67fb8428119ce96d995738aa61bc) together. Other implementation pins carry forward from Phase 20.

Each line API listener has eight workers and a queue for 16 additional accepted sockets. A connection keeps its worker until disconnect. Further accepted sockets close when the queue is full. Close unused connections promptly. Each connection has a new authorization identity, its own input buffer and cleanup on disconnect. Reusing a worker does not share a confirmation dialog.

The get handler reads the message, receipt and reception under one core lock. On instant loopback only, a missing lookup can release that lock and wait for an inbound commit for a nominal 2 ms before returning. This can add latency to genuinely missing IDs. Wakeups recheck the requested ID. SQLite durability, authorization, ACK rules and the external client polling interval remain unchanged.

## Release timing

Fresh status calls, with a writer sharing CPU 1. The table shows the median of six batch p95 values in ms and the number of p95 checks within the 1.946 ms threshold. Each batch has 100 calls.

| Workload | Phase 20 | Phase 21 | Passed, 20 → 21 |
| --- | ---: | ---: | ---: |
| During build and simulation | 26.273 | 7.869 | 0/6 → 0/6 |
| After other jobs | 2.918 | 1.398 | 1/6 → 4/6 |
| GitHub-hosted | 1.201 | 0.819 | 6/6 → 6/6 |

Direct loopback, worst ACP127-O batch p95 in ms. Passed counts include six batches each for enqueue, inbox and ACK.

| Run | Enqueue | Inbox | ACK | Passed |
| --- | ---: | ---: | ---: | ---: |
| Local shared CPU · Phase 20 | 8.021 | 25.648 | 36.987 | 15/18 |
| Local shared CPU · Phase 21 | 6.105 | 19.152 | 28.044 | 17/18 |
| Hosted shared CPU · Phase 20 | 2.596 | 9.084 | 10.389 | 18/18 |
| Hosted shared CPU · Phase 21 | 2.321 | 6.988 | 10.501 | 18/18 |
| CPU only · Phase 21 | 7.176 | 13.752 | 37.614 | 17/18 |
| Same disk · Phase 21 | 4.487 | 11.335 | 16.981 | 18/18 |

## Polling and core locks

Separate diagnostic runs with 400 deliveries per version and condition. Each cell shows Phase 20 → 21. Lock measurements cover initial guard acquisitions and exclude reacquisition within the condition-variable wait. The interval spent waiting is included in end-to-end timings.

| Run | Client poll sleeps | Measured read lock acquisitions | Lock acquisition p95 per read (ms) |
| --- | ---: | ---: | ---: |
| Concurrent | 360 → 84 | 3956 → 1768 | 5.299 → 2.329 |
| After other jobs | 382 → 50 | 3976 → 1700 | 2.003 → 1.237 |

## Interpretation

The median batch p95 for fresh status calls fell by 70% under simultaneous compilation, browser simulation and competing I/O. Every Phase 21 median check passed in that run, while all six p95 checks remained above the 1.946 ms threshold. With only the competing writer added locally, p95 passes improved from one to four of six. The hosted comparison cleared all six on both releases. Its median status p95 improved, but the worst status p95 rose from 1.231 to 1.331 ms. Hosted worst ACK p95 also rose slightly.

The live Phase 1 network replay matched all 418 outcomes across 17 profiles with no timing reviews. ACP127-O p95 measured 3.736 ms to enqueue, 11.433 ms to inbox and 15.757 ms to ACK. Status p95 measured 0.538 ms. The baseline replay, controlled comparisons and diagnostic traces cover different workloads.

All 73 native tests, four queue tests, dispatch rollback, worker lifecycle, parallel readers and five simulated browser cases passed. Eight readers checked four messages held under EMCON, then received their own messages after release. A missing ID stayed missing. The worker test checked connection-local authorization, partial lines, exceptions, saturation, blocked writes and restart. Contract checks covered native layers, API bindings, 47 guide pages, controller, scanner and SIS.

The storage controls passed 35/36. CPU-only ACK p95 peaked at 37.614 ms. Same-disk checks passed 18/18. The local and hosted comparisons plus storage controls cleared all 24 candidate inbox p95 checks. Ten reviews remain across the full set of candidate runs, eight for fresh status p95 and two for frame ACK p95.

**Keep Network #6 open.** The local shared-CPU comparison improved from 15/18 to 17/18. Worst inbox p95 fell from 25.648 to 19.152 ms, although median batch p95 rose from 11.978 to 12.989 ms. The last candidate batch missed the ACK threshold at 28.044 ms versus 27.851 ms. Trial 11 reached inbox at 12.473 ms and ACK at 28.044 ms. Trial 12 reached inbox at 87.681 ms and ACK at 113.280 ms. Rank 24 determines the gate, so an individual spike can exceed the limit even when the batch passes. There was no quota increment during that comparison. The timings alone cannot identify the cause. Next, trace the receiver's ACK scheduling and the sender's completion path together under writer load.

Strict timing qualification failed. The default release check verifies the archived results and functional evidence, including the recorded misses. Physical validation remains with the bench agent.

## Verify

Run `bash verify-phase21.sh release21` with the [workflow dependencies](../../.github/workflows/performance.yml). The default check validates archived results and functional outcomes. Use `PHASE21_STRICT=1` to reject recorded timing reviews. For a smaller disposable build use `bash prepare-workers.sh storage21`. See the [Audit procedure](https://github.com/Alex-Pennington/mARScom-audit/tree/4357300cc073186880d064c7c202091aa62af3ae/phase21#reproduction) for fresh comparisons.
