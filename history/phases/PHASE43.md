# Phase 43 · BBS startup, receipt counts and delivery commits

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Audit and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/e8764df2b0be046e928dd1d8610cbc170b94221e/phase43) · [Historical misses](https://github.com/Alex-Pennington/mARScom-audit/blob/e8764df2b0be046e928dd1d8610cbc170b94221e/phase43/evidence/prior.json) · [Current misses](https://github.com/Alex-Pennington/mARScom-audit/blob/e8764df2b0be046e928dd1d8610cbc170b94221e/phase43/evidence/delivery.json) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50527810971)

**The BBS regression test passes. Timing qualification failed. Keep Network #6 open.** The release missed eight delivery gates and two status p95 gates, all locally. Both hosted runs passed every release gate. The worst individual direct status call reached 57.034 ms.

## Changes and controls

[Apps](https://github.com/Alex-Pennington/mARScom-apps/commit/91b66521fb178aa17c888a63a602cc1db6c8baad) now holds the shared registry mutex only for membership operations. Each core has its own lock for opening and retiring its BBS engine. Opening a database and joining the pump thread happen outside the shared lock. Existing callers must still finish using engine references before shutdown.

The migration test pauses B inside SQLite open and starts a second lookup for B. A must return its existing engine before B resumes. Linked against the previous core, the test failed the one-second A lookup check. The new core passed, opened B once for both callers and supported repeated stop and reopen. This addresses the [Phase 42 startup overlap](PHASE42.md) in a single process.

[Network](https://github.com/Alex-Pennington/mARScom-network/commit/c81c1520aa81eb8e8fa788b63bff540d779835be) streams distinct receipt IDs through the existing receipt index and looks up the outbound messages by key. Duplicate receipt IDs count once. Inbound messages, orphan associations and uncommitted changes stay excluded. The assembled Store copies match. No schema, durability, placement or threshold change.

[SQLite 3.46.1 synthetic benchmark](https://github.com/Alex-Pennington/mARScom-audit/blob/e8764df2b0be046e928dd1d8610cbc170b94221e/phase43/evidence/receipts.json) using 10,000 messages and 20 timed reads per query

| Linked rows | Previous median ms | Current median ms | Previous VM instructions | Current VM instructions |
|---:|---:|---:|---:|---:|
| 0 | 1.022 | 0.002 | 48,014 | 19 |
| 100 | 1.567 | 0.082 | 48,564 | 1,534 |
| 10,000 | 6.233 | 4.736 | 103,014 | 151,023 |

The dense case used more instructions despite lower median elapsed time. The in-memory benchmark isolates this query. It does not predict end-to-end tail latency on a durable station database.

## Reconstructing the 43 misses

The verifier recomputed the 24th ordered observation among 25 for each historical precedence and gate and reproduced the [Phase 42](PHASE42.md) summary. The archive contains 20 inbox, 15 ACK, six O enqueue and two P enqueue misses. It recorded competing writes by window but lacked per-commit WAL timestamps. Exact historical overlap is unknown.

Of those 43 positions, 41 passed this time. Original client local batch 15 again missed inbox and ACK. Six other positions missed. These are independent workloads. Matching positions do not identify a recurring message or establish that the code changes caused the improvement.

| Release client | Calls above 1.946039 ms | Peak ms | Delivery misses | Batch checks passed |
|---|---:|---:|---:|---:|
| Original | 18 / 4,800 | 4.728 | 6 | 281 / 288 |
| Direct | 12 / 4,800 | 57.034 | 2 | 285 / 288 |

Direct local batch 1 missed O frame ACK at 30.568 ms and batch 13 missed O enqueue at 11.478 ms. Direct inbox peaked at 20.816 ms against 20.820 ms. Both clients missed one status p95 gate each. All P enqueue gates passed. No local CPU throttling was recorded. The direct status peak occurred in batch 4, trial 4.

## Writer overlap

The [diagnostic replica](https://github.com/Alex-Pennington/mARScom-audit/blob/e8764df2b0be046e928dd1d8610cbc170b94221e/phase43/evidence/calls.json) associated 9,600 deliveries with 28,800 transactions, checking every sync against its station WAL and commit interval. The following local figures pool both clients and all precedences.

| Station WAL | Overlapping commits / 3,200 | Overlap p95 ms | No overlap p95 ms |
|---|---:|---:|---:|
| A enqueue | 353 | 4.851 | 1.934 |
| B receive | 344 | 3.931 | 1.588 |
| A ACK | 399 | 4.262 | 2.000 |

Overlap meant a WAL flush intersected a writer's write and sync interval. Long operations have more opportunity to overlap. Of seven diagnostic p95 exceedances, only two had any overlap on their measured path. Six had their largest elapsed component before one of the measured transaction locks, including all three direct exceedances before enqueue lock acquisition. The remaining one was dominated by the receiver commit. The replica does not assign a cause to a particular release call. Next separate client scheduling, API admission and dispatch before the enqueue lock, and investigate the release status outlier independently.

## Verification

All 418 baseline outcomes matched across 17 profiles without timing reviews. Replay status p95 was 0.335 ms, O enqueue 2.778 ms, inbox 9.309 ms and ACK 10.648 ms. All 73 native tests, three standalone Network suites, 13 audit tests, live freshness, contracts, API, 47 guide pages, controller, scanner, SIS and five simulated browser cases passed.

The offline run used controller 6ca0f486 with the Phase 43 performance core. Deployment pins remain under bench control. [Issue #1](https://github.com/Alex-Pennington/mARScom/issues/1) carries e17 and T6 coordination. No radio or deployment work was performed.

Run `bash verify-phase43.sh release43` in a fresh destination. Ordinary CI verifies the archive and reports qualification separately. PHASE43_FULL=1 adds live software checks. PHASE43_CANDIDATE=1 enforces direct and replay gates. PHASE43_STRICT=1 adds the original client. Both qualification modes return 1.
