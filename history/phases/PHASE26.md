# Phase 26 · Receiver wakeups, inbox setup and enqueue latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/b84102d93eccce2527407434c60e403e26e7786f/phase26) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50409835124) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**The Phase 25 batch enqueue spike cleared in this run. Network #6 remains open.** Local worst batch enqueue p95 fell from 10.639 to 9.128 ms. Both split and batch passed all 72 delivery checks and all 24 status p95 checks across the two hosts. Prefer split CPUs where available for the largest observed enqueue margin. The untreated local shared control still missed enqueue by 0.012 ms, inbox by 0.489 ms and ACK by 2.185 ms. Status p95 also missed in the baseline replay and eight shared batches.

## Implementation

Build [Network 6556be4](https://github.com/Alex-Pennington/mARScom-network/commit/6556be41e62cd5f164dd2ad51f503a979278d738) and [Apps df6e9ad](https://github.com/Alex-Pennington/mARScom-apps/commit/df6e9ad72dd582b82190f712194af9ceb88db048) together. The other implementation pins carry forward from Phase 25.

* **Wakeups.** Instant loopback registers readers by message ID under the same mutex that protects the receive transaction. After commit the receiver marks matching readers ready and signals them after releasing the core lock. Multiple readers can wait on one ID. Timeouts and shutdown remove registrations. Unrelated arrivals no longer cause every waiter to reread SQLite. The 2 ms wait policy is unchanged. Actual elapsed time can exceed it during scheduling or lock reacquisition.
* **Inbox.** Startup checks for the three tables and receipt index in the current database. A transaction creates missing objects before serving requests. Reopening a complete database skips the migration. There is no process-wide path cache. Polls keep separate connections but no longer execute schema statements. Startup also skips a recovery write when there are no flagged repeats.
* **Enqueue.** Admission constructs the message and event text before taking the core mutex. SQLite 3.35 and newer reuse a prepared UPDATE RETURNING for channel, station and sequence allocations. A new key is seeded at zero and goes through the same update. Older SQLite retains the prior allocation path. Serial changes and queue insertion stay in the same durable instant-loopback transaction. Notification still follows commit. No SQLite durability, ACK, API or timing policy changed.

An early build inserted a first-use serial directly and bypassed a BEFORE UPDATE fault trigger. The existing rollback test caught this. The final build preserves that trigger and the hosted workflow requires the core test before timing. All Phase 26 measurements below use the corrected build.

## Release results

The core and polling client used CPUs 0 and 1. Shared ran two writers on the same CPUs, split moved writers to 2 and 3 and batch lowered writer priority on the shared CPUs. Both hosts ran all six policy orderings. Each batch included 100 fresh status connections and 100 deliveries. Delivery checks cover the p95 of 25 ACP127-O messages for enqueue, inbox and frame ACK. Enqueue p95 must stay within 9.309 ms. Status p95 must stay within 1.946 ms.

| Host and policy | Phase 25 worst enqueue | Phase 26 median enqueue p95 | Phase 26 worst enqueue | Enqueue passes | Status p95 passes | Delivery passes |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Local shared | 8.565 | 7.315 | 9.321 | 5/6 | 2/6 | 15/18 |
| Local split | 3.851 | 3.189 | 5.060 | 6/6 | 6/6 | 18/18 |
| Local batch | 10.639 | 5.584 | 9.128 | 6/6 | 6/6 | 18/18 |
| Hosted shared | 4.798 | 4.048 | 5.419 | 6/6 | 2/6 | 18/18 |
| Hosted split | 1.007 | 1.013 | 1.201 | 6/6 | 6/6 | 18/18 |
| Hosted batch | 3.976 | 4.112 | 4.752 | 6/6 | 6/6 | 18/18 |

All enqueue times are in milliseconds. The two phases ran in different host windows, so differences between runs include changes in host load.

## Where the time went

In an interleaved comparison of the two local builds, median thread CPU time for a channel, station and sequence allocation fell 23.6% from 30.87 to 23.57 µs. Each build had four measured runs of 12,000 triplets. Both serial wrap points were checked. The timer excluded the durable commit. Release timings include it.

A separate instrumented executable linked each admission and subsequent polls to the same message. Each row covers 600 diagnostic admissions. Request includes connection and worker scheduling until the handler starts. SQL excludes transaction boundaries. Dispatch includes the remaining handler work. Response includes trace output and client decoding. P95 columns are ranked independently. The last two columns describe one observed request. All times are milliseconds.

| Host and policy | Total p95 | Request | Mutex | Begin | SQL | Commit | Dispatch | Response | Worst | Largest part of worst |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Local shared | 7.388 | 3.117 | 0.007 | 0.008 | 0.330 | 4.449 | 1.505 | 1.632 | 18.965 | dispatch 6.865 |
| Local split | 3.508 | 0.424 | 0.007 | 0.011 | 0.388 | 2.005 | 0.390 | 0.923 | 19.762 | commit 11.341 |
| Local batch | 6.071 | 0.755 | 0.021 | 0.008 | 0.284 | 3.212 | 0.947 | 0.815 | 28.805 | commit 22.155 |
| Hosted shared | 4.155 | 0.947 | 0.007 | 0.005 | 0.150 | 2.512 | 0.406 | 1.045 | 7.498 | request 4.060 |
| Hosted split | 1.158 | 0.187 | 0.007 | 0.005 | 0.161 | 0.509 | 0.334 | 0.146 | 2.515 | commit 2.068 |
| Hosted batch | 4.195 | 0.948 | 0.008 | 0.005 | 0.149 | 1.962 | 0.428 | 1.043 | 6.345 | commit 4.240 |

Commit was the largest p95 component in all six groups. The longest diagnostic admission spent 22.155 of 28.805 ms in commit. This interval includes time off CPU and does not isolate disk flush latency. Admission mutex p95 stayed at or below 0.021 ms. The slowest local shared admission recorded 9.771 ms of worker scheduler wait, which overlaps the measured stages. The diagnostic and release runs used separate requests, so these observations cannot explain a specific release miss.

### Polls

Every measured poll must show zero schema statements. Arrival includes the receiver condition wait and reacquisition of the application mutex. The subsequent message lookup is now outside that interval. The 10 ms cutoff is diagnostic only. P95 times are in milliseconds.

| Host and policy | Side | Polls | Handler | SQLite | Mutex | Arrival | Reply | At least 10 ms |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Local shared | receiver | 692 | 9.000 | 3.334 | 2.155 | 6.181 | 0.236 | 21 |
| Local shared | sender | 801 | 5.804 | 1.775 | 3.827 | 0.000 | 0.150 | 1 |
| Local split | receiver | 628 | 6.579 | 2.015 | 0.062 | 4.682 | 0.316 | 5 |
| Local split | sender | 642 | 2.950 | 1.658 | 1.355 | 0.000 | 0.228 | 3 |
| Local batch | receiver | 671 | 8.060 | 2.325 | 1.447 | 5.002 | 0.309 | 10 |
| Local batch | sender | 819 | 4.003 | 1.512 | 2.404 | 0.000 | 0.175 | 3 |
| Hosted shared | receiver | 779 | 7.395 | 1.394 | 2.919 | 6.106 | 0.186 | 2 |
| Hosted shared | sender | 755 | 4.126 | 1.495 | 2.954 | 0.000 | 0.122 | 0 |
| Hosted split | receiver | 600 | 3.002 | 1.255 | 0.003 | 2.134 | 0.200 | 1 |
| Hosted split | sender | 621 | 1.149 | 0.833 | 0.449 | 0.000 | 0.119 | 0 |
| Hosted batch | receiver | 769 | 7.018 | 1.298 | 3.083 | 5.806 | 0.192 | 1 |
| Hosted batch | sender | 795 | 4.483 | 1.493 | 3.690 | 0.000 | 0.123 | 0 |

None of 8,572 polls executed inbox schema statements. Of 47 polls taking at least 10 ms, arrival led 25, SQLite 11, mutex acquisition nine and response work two. Phase 25 had 46 slow polls out of 8,480. Overall slow-poll frequency was essentially unchanged. Arrival remains the leading contributor and includes time waiting for delivery.

## Verification

* All 418 Phase 1 outcomes matched across 17 profiles. ACP127-O replay p95 was 5.652 ms for enqueue, 16.412 ms for inbox and 23.267 ms for frame ACK. All three passed.
* Fresh status median was 0.342 ms. The p95 reached 4.430 ms against 1.946 ms. Nine of the ten samples above that reference occurred in the first eleven requests, including 144.682 and 100.832 ms on trials 5 and 6. The replay recorded zero CPU quota throttles. These samples lack internal traces, so the source of this early burst remains unresolved. Keep the first requests in qualification and trace startup alongside fresh connections in a follow-up.
* Both standalone Network tests and all 73 integrated native tests passed. Additional checks covered queue behavior, concurrent views, failed admission rollback, preserved counters and inbox flags on reopen, service plans, workers and CPU placement.
* Layer contracts, API bindings, the 47-page guide, controller, scanner and SIS checks passed. All five Chromium scenarios passed with simulated stations, including refusal without a controller, bidirectional delivery, standing grant revocation, relay and protected traffic.
* The evidence verifier passed. Strict mode exited 1 with one review for replay status p95. It counts replay, split and batch. Shared controls are reported separately.

Use `bash verify-phase26.sh release26` with a new directory. Set `PHASE26_FULL=1` to rerun live software tests and `PHASE26_STRICT=1` to reject timing reviews. The [admission workflow](../../.github/workflows/admission.yml) rebuilds and reruns the writer comparison. Physical station testing remains with the bench lead in issue #1.
