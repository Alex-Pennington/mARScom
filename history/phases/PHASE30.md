# Phase 30 · ACK mutex contention and shared-host status latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/3d6efe6179d4d9b52dd5d6d3fa077c7b74b45bbf/phase30) · [Mutex crossover](https://github.com/Alex-Pennington/mARScom/actions/runs/50422719030) · [Two-CPU comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50423513190) · [Bench reply](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7858096469)

**Use split placement when four logical CPUs are available.** It passed 12/12 status p95 checks and 36/36 delivery checks across both hosts. Compact placement also eliminated observed status misses on two CPUs, but its hosted delivery tails exceeded the limits. Strict qualification failed with nine reviews. Keep Network #6 open.

## What changed

[Network ab8b11e](https://github.com/Alex-Pennington/mARScom-network/commit/ab8b11eadebcefe56c3dd29ea51cd74a4fd64d19) serializes zero-gap instant loopback bytes on a dedicated parser lock. Incomplete fragments return before competing with the sender for the core mutex. Complete frames, bad frames, loose bytes and drops still enter the protected path. [Apps f1a966e](https://github.com/Alex-Pennington/mARScom-apps/commit/f1a966e0e4d0afddc0fb7ed578de4f58dde26952) preserves drop reporting. Timed and radio parsing, ACK acceptance and SQLite durability are unchanged.

Each of 4,800 diagnostic ACKs per version arrived in six chunks. The prior probe observed 28,800 core acquisitions. The new probe observed 4,800. The stream mutex is separate. The [owner breakdown](https://github.com/Alex-Pennington/mARScom-audit/blob/3d6efe6179d4d9b52dd5d6d3fa077c7b74b45bbf/phase30/evidence/owners.json) measures critical sections overlapping waits. Total time through the final acquisition includes earlier waits. This catches delays moving from the first callback to the last.

Across matched batches, cumulative callback time through final acquisition fell 12.1% from 3,440.643 to 3,022.777 ms. Core wait alone fell 2.7% from 2,710.831 to 2,637.455 ms. Fewer lock calls did not eliminate contention. The largest observed holder was handle_tx_done (1,253.732 to 1,175.882 ms), followed by tick (557.723 to 540.761 ms) and message_view (51.223 to 40.253 ms). Another 880.511 ms of candidate waits lacked an observed holder. Scheduling, handoff and incomplete coverage are possible contributors.

On ordinary shared CPUs, p95 from callback start through final acquisition fell from 4.035 to 3.089 ms locally and from 2.350 to 1.986 ms hosted. Seven of eight host and policy combinations improved on that measure. Local batch rose from 2.207 to 2.270 ms. The probes add overhead, so release qualification uses separate uninstrumented calls.

## Status under writer load

Each row covers six batches per host. Status uses 100 fresh connections per batch against 1.946039 ms. Delivery checks score enqueue, inbox and frame ACK p95 for 25 priority O messages per batch. Shared rows are controls. The two-CPU follow-up ran separately with its own control.

| Placement | Status passed | Worst local p95 ms | Worst hosted p95 ms | Delivery passed |
| --- | ---: | ---: | ---: | ---: |
| Shared | 7/12 | 5.601 | 1.968 | 32/36 |
| Split | 12/12 | 0.857 | 0.264 | 36/36 |
| Batch | 12/12 | 0.853 | 1.914 | 36/36 |
| Idle | 6/12 | 0.785 | 2.019 | 36/36 |
| Two-CPU shared | 2/12 | 4.383 | 3.120 | 29/36 |
| Two-CPU compact | 12/12 | 0.805 | 0.459 | 33/36 |

All status medians passed. No quota throttles were recorded. Six hosted idle status misses and two hosted compact inbox misses plus one ACK miss account for all nine strict reviews. Worst hosted compact inbox and ACK p95 reached 61.527 and 62.623 ms. Both competing writers made progress. Compact recorded 911 syncs versus 1,720 shared on the hosted runner and 895 versus 1,401 locally. Durations vary, so counts alone cannot establish throughput. Batch passed this time with little hosted margin. Investigate compact delivery and unattributed waits before relying on it for time-critical traffic.

## Operating guidance

Use [shared-host.sh](shared-host.sh) for cooperating Linux processes on a disposable software host. Choose CPUs within the allowed affinity and check the physical topology and quota. The split preset uses 0,1 for API and client and 2,3 for competing jobs. Compact uses 0 and 1 respectively. For other IDs use the underlying cpu-plan.py with explicit masks. Launch each process separately with the same preset.

```sh
core=candidate/station-core/P/src/appliance-core
bash shared-host.sh "$core" split foreground "$api" "$@"
# In separate shells with the same core path
bash shared-host.sh "$core" split foreground "$client"
bash shared-host.sh "$core" split background "$writer"
```

This requires control of the competing jobs. Existing processes, unrelated tenants and host policy are unaffected. Keep safety and radio services outside this experiment. SCHED_IDLE is an experimental option for deferrable background work only. It may starve and failed the hosted status check in every batch.

## Verification

All 418 Phase 1 outcomes matched across 17 profiles without a timing review. Replay status p95 was 0.569 ms. Priority O enqueue, inbox and frame ACK p95 measured 3.159, 11.746 and 14.382 ms. Layer, API, 47-page guide, controller, scanner and SIS contracts passed. Both standalone Network tests, four queue cases, dispatch and admission rollback, worker, status, reader, placement and trace checks passed.

The first native run overlapped browser work and aborted in test_web after an empty API reply reached substr(1). It passed three isolated repetitions and the full separate 73-test run. The cause is unconfirmed. Native evidence records the separate run. Five simulated browser cases passed without retries using the Phase 22 simulation stand and the new release core. The cases covered refusal without a controller, two-way exchange, kiosk authorization, relay and protected traffic.

Use `bash verify-phase30.sh release30` with a new destination. PHASE30_FULL=1 adds live software suites. PHASE30_STRICT=1 rejects replay and non-control timing reviews. A green evidence verification job can reproduce a failed qualification. No threshold changes.

See [station handoff](../../STATIONS.md) for offline packaging checks and remaining promotion and bench gates. No deployment, physical radio tests or parent changes.
