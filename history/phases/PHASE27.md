# Phase 27 · Startup status, scheduling and durable commits

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/bc31ab5eb8741a199b3a6c86602fcae3519f9ff3/phase27) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50411879190) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**Keep Network #6 open.** The Phase 26 startup burst did not recur in replay. Under shared CPU load, 178 of 197 slow diagnostic status calls recorded runnable delays of at least half their duration. Separate CPUs removed those diagnostic status outliers, but the local release still missed one split status gate. The longest measured commit spent 20.224 ms inside WAL sync with only 0.033 ms of runnable delay. Investigate scheduling and storage independently.

The release uses [Apps df6e9ad](https://github.com/Alex-Pennington/mARScom-apps/commit/df6e9ad72dd582b82190f712194af9ceb88db048) and [Network 6556be4](https://github.com/Alex-Pennington/mARScom-network/commit/6556be41e62cd5f164dd2ad51f503a979278d738), as in Phase 26. The local executable matches the previous SHA-256. The hosted build compiles the pinned sources independently. This phase changes only audit instrumentation and index automation. SQLite durability, scheduling defaults, public contracts and thresholds are unchanged.

## Release qualification

Each host ran six orderings of three policies. The foreground pair used CPUs 0 and 1. Two competing writers either shared those CPUs, ran separately on CPUs 2 and 3, or shared the foreground CPUs under lower-priority batch scheduling. Each batch opened 100 fresh status connections and sent 100 messages. The delivery gates use 25 priority O messages per batch. Times below are the worst batch p95 in milliseconds. Limits are 1.946 for status, 9.309 for enqueue, 20.820 for inbox and 27.851 for ACK.

| Host and policy | Status | Status passes / 6 | Enqueue | Inbox | ACK | Delivery passes / 18 | CPU throttle events |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Hosted shared | 3.304 | 0 | 6.126 | 13.751 | 18.034 | 18 | 0 |
| Hosted split | 0.453 | 6 | 2.509 | 7.994 | 10.899 | 18 | 0 |
| Hosted batch | 1.834 | 6 | 4.776 | 24.010 | 28.992 | 16 | 0 |
| Local shared | 3.809 | 1 | 11.085 | 20.332 | 34.099 | 16 | 0 |
| Local split | 3.257 | 5 | 9.525 | 22.912 | 30.047 | 15 | 0 |
| Local batch | 0.848 | 6 | 8.146 | 12.568 | 20.370 | 18 | 0 |

Split and batch passed 67 of 72 delivery gates, 23 of 24 status p95 gates and all 24 status median gates. Local split missed status in batch 2, then all three delivery gates in batch 3. Hosted batch missed inbox and ACK in batch 6. Priority O trials 11 and 13 there took only 3.962 and 3.623 ms to enqueue but 27.030 and 24.010 ms to reach inbox. This points to delay after enqueue for those messages. Local batch passed every p95 check despite one 45.853 ms enqueue in batch 2, trial 20. With 25 samples, the second largest value determines p95.

The uninstrumented replay matched all 418 outcomes across 17 profiles. Status p95 fell from 4.430 to 0.524 ms, with a 0.762 ms maximum. Priority O enqueue p95 was 8.444 ms. Inbox and ACK p95 exceeded their review limits at 23.779 and 30.469 ms. Trials 18 and 19 drove both misses. Trial 19 enqueue reached 76.633 ms, with adjacent Z and P sends at 35.33 and 49.95 ms. The burst spanned multiple priorities. The local replay recorded no CPU quota throttling.

## First requests and scheduling

Phase 26 recorded nine of ten slow replay requests within trials 1–11. We kept that window fixed. Each instrumented pair recorded readiness separately, followed by 100 timed status calls. Idle adds six starts on each host without injected writers. The table pools diagnostic samples within each group. Durations are milliseconds. The two counts above 1.946 ms are individual samples. Wait counts slow samples where the client or worker recorded runnable delay of at least half the request duration.

| Host and policy | Readiness p95 | Early p95 | Later p95 | Early above / 66 | Later above / 534 | Wait | Worst |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Hosted idle | 1.219 | 0.664 | 0.555 | 0 | 0 | 0 | 0.761 |
| Hosted shared | 4.742 | 3.646 | 3.452 | 18 | 111 | 119 | 5.296 |
| Hosted split | 1.312 | 0.681 | 0.595 | 0 | 0 | 0 | 0.857 |
| Hosted batch | 2.344 | 0.944 | 1.852 | 2 | 22 | 22 | 3.712 |
| Local idle | 7.631 | 1.418 | 0.753 | 1 | 5 | 3 | 3.373 |
| Local shared | 10.113 | 4.795 | 4.086 | 10 | 58 | 59 | 10.925 |
| Local split | 10.333 | 0.986 | 0.664 | 0 | 0 | 0 | 1.457 |
| Local batch | 6.875 | 4.722 | 0.559 | 4 | 6 | 8 | 5.925 |

Across 48 fresh starts we recorded 96 readiness calls. Each readiness p95 above uses only 12 observations and therefore equals the maximum. Of 4,800 timed diagnostic requests, 35/528 early calls (6.6%) and 202/4,272 later calls (4.7%) exceeded the reference. Release calls under load showed similar early and later rates of 24/396 (6.1%) and 163/3,204 (5.1%). Early requests deserve continued coverage, but the delays persisted throughout the run.

In 211 of 237 slow diagnostic requests, at least one thread recorded runnable delay of half the call or more. Reply time was the largest interval in 109, worker entry to handler start in 99, client start to worker entry in 23 and handler execution in six. The hosted shared worst case included 4.575 ms client runnable delay in 5.296 ms. The local shared worst took 10.925 ms with 8.306 ms before worker entry. We cannot attribute the earlier Phase 26 burst retrospectively.

The client measures a fresh connection through response decoding. Worker wait starts after entry to the client loop. Delays before entry include client work, connection setup and worker scheduling. The trace cannot separate them fully. Logging also affects diagnostic reply time. Only the release determines pass counts.

## Durable commit tails

Each group contains 600 diagnostic admissions. The probe times SQLite COMMIT and the issuing thread's nested WAL synchronization calls. The 5 ms cutoff selects samples for investigation. WAL and wait counts show how often each accounted for at least half the slow commit. They can overlap. The last four columns describe the same worst commit, in milliseconds.

| Host and policy | Commit p95 | At least 5 ms | WAL ≥ half | Wait ≥ half | Worst | WAL | Commit wait | Wait within WAL |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Hosted idle | 0.540 | 1 | 1 | 0 | 5.287 | 5.182 | 0.000 | 0.000 |
| Hosted shared | 3.281 | 4 | 4 | 1 | 9.230 | 9.098 | 2.376 | 2.376 |
| Hosted split | 0.568 | 0 | 0 | 0 | 3.939 | 3.851 | 0.000 | 0.000 |
| Hosted batch | 3.020 | 4 | 2 | 1 | 14.655 | 14.513 | 2.553 | 2.553 |
| Local idle | 1.913 | 1 | 1 | 0 | 5.714 | 5.555 | 0.040 | 0.040 |
| Local shared | 5.352 | 35 | 33 | 29 | 10.671 | 10.555 | 2.937 | 2.937 |
| Local split | 2.293 | 8 | 7 | 1 | 14.052 | 13.913 | 0.000 | 0.000 |
| Local batch | 3.069 | 10 | 10 | 5 | 20.409 | 20.224 | 0.033 | 0.033 |

Of 4,800 admissions, 63 commits took at least 5 ms. WAL sync covered at least half the commit in 58 and runnable delay covered at least half in 37. Local shared had 29 scheduler-heavy cases among 35 slow commits. The longest local batch commit took 20.409 ms including 20.224 ms in WAL sync, 0.102 ms of CPU inside that sync and 0.033 ms of runnable delay. The longest local split commit spent 13.913 ms in WAL sync with zero measured runnable wait. Scheduler delay alone cannot explain these cases. Sync wall time includes kernel and storage waits and cannot identify a specific device fault.

For the next comparison, preserve FULL durability and capture lightweight scheduler and sync counters on the same slow delivery, including receiver and ACK commits. The current diagnostic and release runs use different requests, so the traces cannot assign a cause to an individual release miss.

## Verification and reproduction

Both standalone Network tests, 73 native tests and five simulated Chromium scenarios passed. The scenarios covered refusal without a controller, bidirectional delivery, grant revocation, relay and protected traffic. Layer boundaries, API bindings, 47 guide pages, scanner, controller, SIS, service plans, queue rollback, worker and concurrent reader checks passed. The hosted runner rebuilt the release and passed the core test. The artifact storage endpoint denied download, so we recovered both compressed JSONL streams from the workflow log and checked gzip integrity, binary identities, writer progress and sample counts.

The evidence verifier passed. Strict mode exited 1 with eight timing reviews across replay (two), local split (four) and hosted batch (two). Shared controls are separate. No timing thresholds were changed.

Run `bash verify-phase27.sh release27` with a new directory to verify the pinned stack and evidence. Set `PHASE27_STRICT=1` to enforce recorded replay, split and batch gates. Set `PHASE27_FULL=1` to rebuild and rerun the software suite. The [startup workflow](../../.github/workflows/startup.yml) reruns the writer comparison and idle controls. All development stations were disposable simulations. Hardware work stays with the bench agent through issue #1.
