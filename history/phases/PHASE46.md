# Phase 46 · Polling, route CPU and SQLite durability

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Method and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/6baf42dce5897dbece5bd5780cd2b1b9b94b2b20/phase46) · [Diagnostic profiles](https://github.com/Alex-Pennington/mARScom-audit/blob/6baf42dce5897dbece5bd5780cd2b1b9b94b2b20/phase46/evidence/profile.json) · [Release gates](https://github.com/Alex-Pennington/mARScom-audit/blob/6baf42dce5897dbece5bd5780cd2b1b9b94b2b20/phase46/evidence/summary.json) · [Hosted runs](https://github.com/Alex-Pennington/mARScom/actions/runs/50538813579)

**Timing qualification failed. Keep Network #6 open.** A single local O enqueue p95 and 18 individual local status requests exceeded their limits. Both hosted releases passed. Diagnostic traces point to message lookup and response construction during polling, address-book CPU during route selection and WAL synchronization during delivery. These are separate measurements from the release failures.

## Release results

The [Phase 45](PHASE45.md) release was unchanged at Apps 91b6652 and Network c81c152. We reused the matching local binary. Two GitHub runners built independently. Each host ran eight control/direct/direct/control rotations under two unpaced synchronous writers. Only the status client differs between arms. Each batch checks status median and p95, O and P enqueue p95, O inbox p95 and O ACK p95. All 192 status batch gates and 383 of 384 delivery gates passed.

The [failed delivery check](https://github.com/Alex-Pennington/mARScom-audit/blob/6baf42dce5897dbece5bd5780cd2b1b9b94b2b20/phase46/evidence/delivery.json) was local control batch 8. O enqueue ranked at 9.611 ms against 9.309 ms. The batch recorded no throttling. Phase 45 had two delivery misses and 19 individual status exceedances. With unchanged code and variable host load this difference does not establish a fix.

| Run and client | Batch passes | Status over 1.946039 ms | Peak status ms |
|---|---:|---:|---:|
| local control | 95/96 | 12/1,600 | 23.827 |
| local direct | 96/96 | 6/1,600 | 17.172 |
| hosted control | 96/96 | 0/1,600 | 0.494 |
| hosted direct | 96/96 | 0/1,600 | 0.928 |
| repeat control | 96/96 | 0/1,600 | 0.98 |
| repeat direct | 96/96 | 0/1,600 | 0.696 |

## Polling after commit

Times are p95 / maximum in milliseconds, measured from the receiver or ACK commit marker to client observation. Each host profile covers 3,200 messages in separate diagnostic runs. The client polls inbox before ACK. An ACK committed early can therefore wait on inbox observation.

| Host | Inbox | ACK | Inbox GETs | ACK GETs |
|---|---:|---:|---:|---:|
| local | 5.2594 / 69.3565 | 3.6357 / 32.7582 | 3420 | 3329 |
| hosted | 2.0192 / 3.9544 | 1.9050 / 3.6570 | 3200 | 3216 |
| repeat | 2.7328 / 7.5130 | 2.3827 / 6.4069 | 3205 | 3218 |

Of 179 local inbox lags above 5 ms, the message view was the largest component in 76 and remaining handler work in 55. Retry sleep led in only four. The longest observation (batch 31, Z position 13) took 69.357 ms with one GET and no sleep. After commit, 50.124 ms went to response construction and 18.101 ms to transmission and client return. Whole-handler counters showed 24.449 ms CPU and 24.017 ms runnable wait. These counters overlap the elapsed breakdown.

Of 74 local ACK lags above 5 ms, 27 were led by response construction and 25 by the preceding inbox check. The worst ACK lag included 28.182 ms waiting on inbox out of 32.758 ms. Reducing the sleep interval alone would leave these examples unchanged. The 5 ms screen is for analysis only.

## Send admission routing

Thread CPU p95 in milliseconds. Each component is ranked independently. Setup includes the active service snapshot. Book covers destination lookup and result handling. The subsequent station identity lookup is outside this interval.

| Host | Setup | Normalize | Book | Service and return | Total CPU | Peak total CPU |
|---|---:|---:|---:|---:|---:|---:|
| local | 0.0041 | 0.0015 | 0.1607 | 0.0058 | 0.1818 | 4.6279 |
| hosted | 0.0023 | 0.0014 | 0.0610 | 0.0041 | 0.0691 | 0.1234 |
| repeat | 0.0037 | 0.0020 | 0.0852 | 0.0049 | 0.0944 | 0.1820 |

The most CPU-intensive route (local batch 27, P position 27) spent 4.621 of 4.628 ms in the address-book stage. That interval took 5.033 ms elapsed with 0.412 ms runnable wait. It includes lookup and copying the result. The trace cannot distinguish individual operations inside book_find.

## SQLite execution and sync

Each row represents 3,200 transactions. Values are independent p95s in milliseconds except the final count. COMMIT remainder excludes time inside matching WAL sync calls. The transaction span also includes application code and probe overhead. WAL time includes any delays while the thread is off CPU. The final column counts transactions where sync alone consumed over half the elapsed interval.

| Host | Transaction | Prepare | Step | COMMIT remainder | WAL sync | Elapsed | WAL majority |
|---|---|---:|---:|---:|---:|---:|---:|
| local | enqueue | 0.0718 | 0.1982 | 0.2057 | 1.8914 | 2.3792 | 3054 |
| local | attempt | 0.0715 | 0.0371 | 0.1153 | 1.7198 | 1.8620 | 3177 |
| local | rx | 0.0598 | 0.0155 | 0.2111 | 1.6860 | 1.9049 | 3183 |
| local | ack | 0.0495 | 0.0321 | 0.1723 | 2.2464 | 2.4294 | 3078 |
| hosted | enqueue | 0.0224 | 0.0571 | 0.0488 | 0.1771 | 0.3162 | 1564 |
| hosted | attempt | 0.0305 | 0.0195 | 0.0423 | 0.1880 | 0.2608 | 2649 |
| hosted | rx | 0.0271 | 0.0096 | 0.0447 | 0.1760 | 0.2561 | 3195 |
| hosted | ack | 0.0398 | 0.0222 | 0.1671 | 0.5835 | 0.7562 | 2178 |
| repeat | enqueue | 0.0300 | 0.0932 | 0.0627 | 0.4944 | 0.6967 | 3157 |
| repeat | attempt | 0.0601 | 0.0276 | 0.0511 | 0.5043 | 0.6057 | 3188 |
| repeat | rx | 0.0294 | 0.0107 | 0.0580 | 0.4942 | 0.5913 | 3200 |
| repeat | ack | 0.0372 | 0.0282 | 0.2154 | 0.9465 | 1.1057 | 2936 |

The probe recorded 38,553 matching WAL sync calls across 38,400 transactions. WAL sync took over half the elapsed time in 12,492 of 12,800 local transactions. Individual peaks differed.

- The longest local enqueue spent 51.954 of 52.627 ms in WAL sync. The longest attempt spent 12.316 of 12.412 ms there.
- The longest receiver transaction spent 8.674 of 15.627 ms in WAL sync and 6.398 ms elsewhere within COMMIT.
- The longest ACK transaction spent 21.900 of 33.225 ms in BEGIN IMMEDIATE and 11.084 ms in WAL sync. Its thread recorded 8.118 ms runnable wait across the transaction. These measurements cannot distinguish database contention from CPU and scheduling costs within BEGIN.

Next, split message view and response serialization by query, profile book_find and measure busy waits and scheduler delays inside BEGIN. Keep existing durability and gate settings. No request in the instrumented run identifies the cause of a specific uninstrumented release miss.

## Verification

All 418 replay outcomes matched across 17 profiles. All 73 native tests, three Network tests and 27 trace verification tests passed. Contract checks covered native layers, API, 47 guide pages, controller, scanner and SIS. All five simulated browser cases passed including controller refusal, protected traffic, bidirectional delivery, standing grant revocation and relay. The two-way case made 344 API calls and checked successful replies against the schema.

[Verify the archive](verify-phase46.sh) in a fresh directory. The verifier reconstructs both prior delivery failures and recomputes the Phase 46 release scores and diagnostic partitions. Archive verification warns on timing misses. PHASE46_CANDIDATE=1 and PHASE46_STRICT=1 enforce the direct and combined gates respectively. Both fail for this evidence.

Only the suite index and Audit changed. No station pins, production code, hardware or deployments changed. [Coordination on #1](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7874544065) leaves e17 and T6 with the bench agent.
