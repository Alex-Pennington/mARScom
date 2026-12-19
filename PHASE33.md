# Phase 33 · Network #6 CPU isolation and priority P

[Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/f5c1c551f447d91be490b5100164c7edb0eaa1e5/phase33) · [Hosted runs](https://github.com/Alex-Pennington/mARScom/actions/runs/50432229299) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**Keep Network #6 open.** Five CPU layouts met all six timing limits on every run. The remaining three produced 22 reviews. The priority P replay regression did not recur, but an isolated slow durable commit remains visible in a separate probe. No production scheduling defaults, SQLite settings, thresholds, delivery rules or station pins changed.

## The previous 47 reviews

The [reconstruction](https://github.com/Alex-Pennington/mARScom-audit/blob/f5c1c551f447d91be490b5100164c7edb0eaa1e5/phase33/evidence/details.json) compares every Phase 32 exception against its raw batch. Of 37 status p95 misses, 30 were on hosted CPUs shared with idle writers. The remaining seven status, two enqueue, two inbox and six ACK misses occurred locally. Some share a message. In compact-idle batch 2, trial 11 already spent 32.572 ms in enqueue. In wide split3 batch 4, trial 5 spent 44.745 ms between inbox and ACK observation. Delays can arise at multiple stages.

## Priority P

Phase 32 trials 6 and 7 took 32.724 and 18.437 ms at enqueue. With 25 samples, the second largest is p95. All precedences use the same loopback admission transaction. The serial, message and queue event commit before wakeup. There was no per-transaction trace of the original replay.

The identical release executable replayed 418/418 outcomes across 17 profiles. Priority P enqueue p95 measured **2.919 ms** against the 11.793 ms review limit and 8.635 ms Phase 1 reference. All 192 loaded P checks passed. Eight additional no-writer release batches passed with a worst p95 of 3.503 ms. None of their 200 priority P requests exceeded the reference limit.

In a separate instrumented pair, batch 3 trial 9 took 49.415 ms. The core mutex took 351 ns. SQLite COMMIT took 33.179 ms, including 27.390 ms in the WAL sync. Scheduler wait inside that sync was 2.691 ms. Another 10.923 ms elapsed from commit completion to client observation. The trace shows one mechanism for a stall. It cannot establish why the original two requests stalled. Retain durable commits and monitor individual tails alongside p95.

## Controlled comparison

Each of three runs rotates eight layouts in eight balanced blocks. Each layout gets 24 batches across the three runs. Each batch scores status median and p95, priority O enqueue, inbox and frame ACK p95, plus priority P enqueue p95. The original five gates passed 938/960. The additional P gates bring this to **1,130/1,152**. The earlier experiment weighted placements differently, so the difference in total misses is descriptive.

| Placement | Foreground CPUs | Writer CPUs | Local passes | Hosted passes | Local durable syncs/s | Local CPU MiB/s |
|---|---|---|---:|---:|---:|---:|
| idle | 0,1 | 0 and 1 | 48/48 | 80/96 | 92.74 | 1,944 |
| reserve | 0,1 | both 1 | 44/48 | 96/96 | 70.38 | 1,127 |
| compact | 0 | both 1 | 48/48 | 96/96 | 83.55 | 1,332 |
| compact-idle | 0 | both 1 | 48/48 | 96/96 | 67.84 | 1,441 |
| split3 | 0 | 1 and 2 | 48/48 | 96/96 | 94.93 | 2,708 |
| split | 0,1 | 2 and 3 | 46/48 | 96/96 | 94.42 | 2,601 |
| dual3 | 0,1 | both 2 | 48/48 | 96/96 | 84.38 | 1,334 |
| dual3-idle | 0,1 | both 2 | 48/48 | 96/96 | 66.56 | 1,380 |

The hosted idle control missed all 16 status p95 gates. Reserve missed three local status gates and one inbox gate. Split missed one local inbox and one ACK gate. No quota throttles were recorded. Rates describe the two synthetic writers, not traffic capacity.

## Choosing a layout

For two CPUs, try compact. With three, split3 delivered the most writer throughput among passing layouts. Try dual3 when two foreground CPUs are needed. It delivered about half the local buffer processing throughput of split3. Use idle scheduling only for deferrable writers. Successful trials do not guarantee future timing on a shared host.

[Run the crossover](https://github.com/Alex-Pennington/mARScom-audit/blob/f5c1c551f447d91be490b5100164c7edb0eaa1e5/phase33/README.md) on the target software host. Use the [optional launcher](qualified-host.sh) with the final Audit checkout, a prepared build and fresh local measurements. For example, run the following software-only checks from the index checkout.

```sh
python3 -B ../mARScom-audit/phase33/qualify.py run.jsonl --cpus 3 --min-syncs 80
bash qualified-host.sh ../mARScom-audit sample run.jsonl dual3 background python3 -c 'import os; print(os.sched_getaffinity(0))'
bash qualified-host.sh ../mARScom-audit sample run.jsonl dual3 foreground --check-services sample/P/src/appliance-core/tests/fixtures/services --services-unlocked
```

The launcher refuses overlapping layouts, mismatched binary hashes, incomplete runs, quota throttling and failed timing checks. It cannot verify the originating host or age of a supplied log. Use the same build, log and layout for cooperating processes. No service or existing process is modified.

## Verification

Run `bash verify-phase33.sh release33` with a new destination. Set PHASE33_FULL=1 to rebuild and run the software suites. PHASE33_STRICT=1 rejects reviews, including the shared CPU controls. Evidence verification can pass while strict timing fails.

All 73 native tests and both standalone Network tests passed. Layer, API, 47 guide pages, scanner, controller, SIS, placement, worker, queue, rollback, admission and dispatch checks passed. The five simulated browser cases covered missing-controller refusal, two-way messaging, kiosk grants, routing through a relay and protected traffic. Six audit tests passed. CI requires both dual3 variants to pass every archived timing check. Hardware work stays with the bench agent.
