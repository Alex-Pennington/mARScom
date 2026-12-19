# Phase 44 · API admission, worker scheduling and dispatch

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Audit and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/834799410328daaf64320f4f36a77515b0d7ca3e/phase44) · [Historical spike](https://github.com/Alex-Pennington/mARScom-audit/blob/834799410328daaf64320f4f36a77515b0d7ca3e/phase44/evidence/prior.json) · [Request traces](https://github.com/Alex-Pennington/mARScom-audit/blob/834799410328daaf64320f4f36a77515b0d7ca3e/phase44/evidence/calls.json) · [Release gates](https://github.com/Alex-Pennington/mARScom-audit/blob/834799410328daaf64320f4f36a77515b0d7ca3e/phase44/evidence/summary.json) · [Hosted runs](https://github.com/Alex-Pennington/mARScom/actions/runs/50530470713)

**Timing qualification failed. Keep Network #6 open.** All 192 status batch checks passed, but 12 individual calls exceeded the limit. Delivery missed 34 of 384 checks, including 28 inbox or frame ACK checks. No production code changed.

## What survives from the 57 ms event

[Phase 43](PHASE43.md) recorded the direct client's fourth call in local batch 4 at **57.033911 ms**. The first five took 3.693, 23.552, 11.654, 57.034 and 5.942 ms. Calls 27 and 74 also exceeded 1.946039 ms. That one batch accounts for 7 of the 12 direct exceedances across three runs.

No cgroup throttling was recorded in the batch. Each competing writer completed 17 cycles during the status window. The longest recorded write and sync took 8.120 ms. The 100 measured requests account for 135.986 ms of a 402.020 ms window that includes setup and work between requests. Assigning the difference to API wait would overstate latency. The release recorded neither thread counters nor worker boundaries for call 4. The cause of that specific event remains unknown.

## Experiment

The [Phase 43 release](PHASE43.md) stayed fixed at Apps 91b6652 and Network c81c152. The local test reused the matching release binary after checking assembled sources. Two GitHub runners built the release independently. Each run used eight control/direct/direct/control rotations, two unpaced synchronous writers on CPUs 0 and 1, and foreground work on CPUs 2 and 3. Each batch measured 100 status requests followed by 25 rounds of Z, O, P and R messages. Only the status client differs between arms. We kept the original thresholds, scheduling policy and SQLite durability.

Each release batch had a separate diagnostic run. A disposable build sampled the client and worker on the same monotonic clock and matched each request by socket pair, command and time. The elapsed partition starts at the client and clips pre-existing listener work. Admission ends when the worker has a complete line. Dispatch then covers parsing, command selection, ACP rendering, validation and route resolution through the point just before the enqueue mutex. Lock acquisition and subsequent work are separate. Thread CPU and runnable waits are supporting measurements that can overlap elapsed stages. Instrumentation adds overhead. Diagnostic timings do not score release gates.

## Release results

Each row represents 16 batches, 1,600 status calls and 1,600 deliveries. The last five columns count failed batch checks. Status combines median and p95. Inbox and frame ACK use O traffic. All times are milliseconds.

| Run | Client | Peak status | Calls over 1.946039 | Status | O enqueue | P enqueue | Inbox | Frame ACK |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| local | control | 2.184 | 1 | 0 | 0 | 1 | 0 | 0 |
| local | direct | 33.154 | 11 | 0 | 0 | 0 | 0 | 0 |
| hosted | control | 0.549 | 0 | 0 | 1 | 1 | 6 | 5 |
| hosted | direct | 1.232 | 0 | 0 | 1 | 2 | 5 | 5 |
| repeat | control | 0.547 | 0 | 0 | 0 | 0 | 1 | 2 |
| repeat | direct | 0.517 | 0 | 0 | 0 | 0 | 2 | 2 |

The worst release status was local direct batch 7, call 3. Calls 1 and 4 in that batch also crossed the limit. Five of 11 direct exceedances were in the first five positions, which account for only 5% of calls. The other six were later. The earlier peak did not recur at its original magnitude. This sample cannot establish a performance improvement. [Delivery ledger](https://github.com/Alex-Pennington/mARScom-audit/blob/834799410328daaf64320f4f36a77515b0d7ca3e/phase44/evidence/delivery.json)

## What the diagnostic requests show

All 19,200 diagnostic calls matched. None used the pending socket queue. Status columns compare p95 in positions 1–5 and 6–100. Send columns cover all four precedences. Pre-lock includes admission and dispatch. Percentiles are ranked independently. Times are milliseconds.

| Run | Client | Early status | Later status | Peak status | Admission p95 | Dispatch p95 | Pre-lock p95 | Pre-lock peak |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| local | control | 0.714 | 0.443 | 3.465 | 0.447 | 0.493 | 0.789 | 26.600 |
| local | direct | 0.730 | 0.378 | 6.317 | 0.424 | 0.419 | 0.796 | 30.778 |
| hosted | control | 0.404 | 0.356 | 0.822 | 0.222 | 0.178 | 0.398 | 1.400 |
| hosted | direct | 0.387 | 0.288 | 0.579 | 0.234 | 0.185 | 0.432 | 1.588 |
| repeat | control | 0.368 | 0.297 | 0.560 | 0.202 | 0.167 | 0.370 | 0.583 |
| repeat | direct | 0.340 | 0.277 | 0.577 | 0.205 | 0.155 | 0.362 | 0.977 |

- **Admission.** Local direct batch 4, O send 18 reached the mutex at 30.778 ms. The worker spent 30.157 ms reading the request while the client send interval lasted 30.431 ms with 30.098 ms of thread CPU. Those intervals overlap. In local control batch 10, O send 70 spent 19.700 ms connecting, including 5.01 ms runnable wait, while the listener was polling. Neither example supports blaming the enqueue mutex for the pre-lock delay.
- **Dispatch.** Local direct batch 1, Z send 33 spent 9.041 ms between route lookup start and service address resolution, including 4.824 ms runnable wait and 4.219 ms CPU. In batch 8, R send 92 spent 12.418 ms in that interval with approximately 12.420 ms CPU and zero recorded runnable wait. The samples show both CPU and scheduling costs. They cannot separate route selection from address resolution.
- **Status.** All 15 diagnostic status exceedances were local. The slowest, direct batch 2 call 23, spent 6.080 of 6.317 ms between response construction finishing and the client completing its read. Server write took 0.019 ms. Client receive recorded only 0.038 ms runnable wait. The remaining time is unresolved. In contrast, control batch 1 call 27 used about 2.95 ms of worker CPU in the final response fields.
- **Delivery.** Screening individual diagnostic O and P sends using their batch p95 limits identified 54 examples. The largest component was the span after mutex acquisition through response construction for all 45 hosted examples and five of nine local examples. This span includes work beyond the critical section. It does not measure mutex hold time. These requests are separate from the 34 failed release gates.

Next, split the client receive interval into readiness, read and return, separate route selection from address resolution, and correlate hosted post-lock work with durable commits and downstream delivery. Retain individual checks alongside batch gates.

## Verification

All 418 baseline outcomes matched in 17 profiles. Native layers, API, 47 guide pages, controller, scanner, SIS, service plans, three Network tests and 14 attribution tests passed. The initial native run failed test_web at secondary listener startup with dependent HTTP and WebSocket failures. The cause remains unconfirmed. It passed alone and the full rerun passed 73/73.

All five simulated browser cases passed, covering controller refusal, protected traffic, bidirectional messaging, standing grant revocation and relay. The two-way test checked 352 API calls. The offline pair matched cb41ec76 and passed seven negative checks. No live station changes. The bench agent retains e17 and T6 through [#1](https://github.com/Alex-Pennington/mARScom/issues/1).

[Verify the archive](verify-phase44.sh) with a fresh directory. Ordinary verification checks evidence integrity and warns about failed timing. Both PHASE44_CANDIDATE=1 and PHASE44_STRICT=1 enforce failing gates for this archive.
