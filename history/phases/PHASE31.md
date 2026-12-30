# Phase 31 · Idle scheduling and compact CPU delivery

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/26d1440b66ec62089691c4da52b1368654b726eb/phase31) · [Two hosted comparisons](https://github.com/Alex-Pennington/mARScom/actions/runs/50426634355) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**The compact-idle preset passed all 90 release checks** on two logical CPUs across the local host and two GitHub jobs. It is an opt-in mitigation for deferrable writers. The full comparison failed strict qualification with 21 reviews in the other configurations. Keep Network #6 open. No physical station changes are proposed.

## Reconstructing the nine Phase 30 reviews

The [exception list](https://github.com/Alex-Pennington/mARScom-audit/blob/26d1440b66ec62089691c4da52b1368654b726eb/phase31/evidence/exceptions.json) identifies each failed batch and the individual trials above its p95 limit. All nine were timing reviews. The messages were delivered.

* **Idle status** had 58 calls above 1.946039 ms among 600 fresh calls, with 7–13 in every batch. The six p95 values fell between 1.980 and 2.019 ms. Excluding startup would not explain the pattern.
* **Compact inbox** missed 20.820 ms in batches 2 and 5. In batch 2, trial 4 spent 20.71 ms reaching enqueue. Trial 24 spent 21.81 ms from enqueue observation to inbox observation. The first delay was already present before receiver processing.
* **Compact ACK** missed 27.851 ms in batch 5. Trials 1 and 5 reached inbox at 70.24 and 61.53 ms. Each observed ACK within another 2.1 ms. Both were already late before ACK observation. Two high trials determine the nearest-rank p95 in 25 sends.

## Two-CPU experiment

The [reserve launcher](shared-host.sh) confines both competing writers to logical CPU 1 with Linux SCHED_BATCH and nice of at least 10. The API and client retain normal scheduling on 0 and 1. CPU 0 stays free of the two cooperating writers. This permits foreground bursts on both CPUs and avoids running SCHED_IDLE writers across both. The launcher refuses to expand an inherited foreground mask missing either CPU. It cannot manage other tenants.

The [follow-up](https://github.com/Alex-Pennington/mARScom/actions/runs/50427070317) kept the original Linux SCHED_IDLE policy while assigning both writers to CPU 1 and the foreground to CPU 0. This compact-idle preset has the same masks as compact. Only the writer scheduling class differs between these two placements.

Each experiment ran locally and on two fresh GitHub workers. The first rotated idle, compact and reserve in all six orders. The second rotated idle, compact and compact-idle. Each placement had six batches per run. Two writers independently performed CPU work and durable 64 KiB overwrites throughout. Status calls opened fresh connections. A separate diagnostic pair recorded client runnable delay and transaction stages including SQLite WAL sync. Probe requests cannot establish what happened to an earlier release request.

## Results

Each row covers 18 batches and 90 checks. Each batch scored status median and p95 over 100 fresh calls, plus priority O enqueue, inbox and frame ACK p95 over 25 sends. All 108 status medians passed. Delivery counts combine the three milestones.

| Experiment | Placement | Status p95 passed | Worst status p95 ms | Delivery passed | Worst inbox p95 ms | Worst ACK p95 ms |
| --- | --- | ---: | ---: | ---: | ---: | ---: |
| First | Idle | 9/18 | 2.024 | 54/54 | 17.149 | 17.995 |
| First | Compact | 18/18 | 1.749 | 54/54 | 13.978 | 15.455 |
| First | Reserve | 17/18 | 3.199 | 54/54 | 17.750 | 18.780 |
| Follow-up | Idle | 10/18 | 2.069 | 54/54 | 20.804 | 23.143 |
| Follow-up | Compact | 17/18 | 2.082 | 52/54 | 23.343 | 25.953 |
| Follow-up | Compact-idle | 18/18 | 1.298 | 54/54 | 10.170 | 14.091 |

Idle missed 17 status batches across the two experiments. During separate instrumented runs, client runnable delay accounted for at least half the wall time in only 25 of 284 slow idle calls. Client scheduling alone cannot explain the distribution. Reserve incurred one local status review. No CPU quota throttling was recorded.

The remaining three reviews occurred together in the first local compact follow-up batch. Trial 21 took 18.267 ms to enqueue and reached the inbox at 24.146 ms. Trial 25 took 2.289 ms to enqueue and another 21.054 ms to reach the inbox. The split between admission and later delays recurred. There is no single proven storage or scheduler cause.

Compact-idle kept release p95 within limits. One separate diagnostic message took 27.320 ms to reach the inbox, with 21.781 ms in the gaps before transaction lock attempts and 2.222 ms in WAL sync. Individual tails remain possible. Both writers advanced throughout. Follow-up sync totals were 7,102 idle, 4,443 compact and 3,953 compact-idle. The workloads differ in duration and CPU allocation. The latency gain may come at a background throughput cost.

## Using the mitigation

On a two-CPU Linux software host, launch the API and client separately in the foreground and each deferrable writer in the background. Use the pinned Apps source directory or a fresh Phase 30 station-core assembly.

```sh
core=candidate/station-core/P/src/appliance-core
bash shared-host.sh "$core" compact-idle foreground -- "$api"
# In separate shells with the same core path
bash shared-host.sh "$core" compact-idle foreground -- "$client"
bash shared-host.sh "$core" compact-idle background -- "$writer"
```

Use only when both logical CPUs 0 and 1 are available and the writer can tolerate starvation. Keep lock owners needed by foreground work, station controllers, safety services and radio workloads out of the idle class. Existing tasks and unrelated host tenants are unaffected. Retain split placement on four-CPU hosts where it was previously qualified.

## Verification and limits

All 418 Phase 1 outcomes matched across 17 profiles. Replay status p95 was 0.547 ms. Priority O enqueue, inbox and frame ACK p95 were 1.521, 6.195 and 8.117 ms. Layer, API, 47-page guide, controller, scanner and SIS contracts passed. Both standalone network tests, 73 native tests, queue, rollback, worker and placement checks passed. Five simulated browser scenarios covered refusal, two-way exchange, kiosk authorization, relay and protected traffic.

The local rerun used the Phase 30 binaries. The collector invoked the pinned Apps CPU planner directly. A separate launcher test found an earlier planner in the reused local source directory. The clean station assembly matched the pinned planner and differed from the reused core tree only in that packaging file. Hosted jobs used fresh builds.

Run `bash verify-phase31.sh release31` with a new directory. PHASE31_FULL=1 adds live software checks. PHASE31_STRICT=1 rejects any release timing review across both comparisons and the baseline replay. A successful evidence verification can reproduce a failed strict qualification.

The scheduling change is opt-in. No application, radio, durability, threshold or station pins changed. The [station handoff](../../STATIONS.md) remains in effect.
