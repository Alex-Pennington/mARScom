# Phase 28 · Scheduler and WAL delays in Network #6

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Raw evidence and method](https://github.com/Alex-Pennington/mARScom-audit/tree/9ba1e727ba93b872a640b9ba86ef4ff875a1948a/phase28) · [Per-message exceptions](https://github.com/Alex-Pennington/mARScom-audit/blob/9ba1e727ba93b872a640b9ba86ef4ff875a1948a/phase28/evidence/exceptions.csv) · [Hosted run](https://github.com/Alex-Pennington/mARScom/actions/runs/50416903942) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**Network #6 remains open.** All messages arrived, but five hosted release timing checks missed their limits. We traced 3,600 diagnostic deliveries and 10,800 commits. For eight of nine priority O ACK observations above 100 ms, WAL synchronization accounted for at least half the elapsed time. The remaining case spent 304.592 ms between enqueue commit and the receiver lock attempt. Instrumenting that gap is the next priority.

## How the measurements connect

We followed each synthetic message through three durable SQLite commits. A enqueues it, B stores the incoming message and pending ACK, then A records receipt of the ACK. The probe checks the expected WAL file on each worker and joins each transaction to the client observations by message ID. It rejects missing or duplicate events. The client verifies delivery content and final state.

The local and GitHub-hosted runners each ran all six orders of three CPU policies. The foreground used CPUs 0 and 1. Two competing writers shared those CPUs, moved to CPUs 2 and 3 (split), or stayed on the foreground CPUs at lower priority (batch). Each batch ran the unmodified release first and a separately linked diagnostic second. Both used fresh disposable databases and 25 rounds of Z, O, P and R traffic. The analysis joins measurements only inside a single run. A diagnostic request cannot establish the cause of a specific untraced release miss or a past Phase 27 spike.

## Release results

Each row covers six batches. Delivery columns show the worst priority O p95 in milliseconds. Unchanged limits are 9.309 for enqueue, 20.820 for inbox, 27.851 for ACK and 1.946 for fresh status. The second largest of 25 delivery observations sets the batch p95.

| Host and policy | Status p95 passes / 6 | Enqueue | Inbox | ACK | Delivery passes / 18 | CPU throttle events |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Hosted shared | 1 | 17.245 | 167.448 | 169.443 | 5 | 0 |
| Hosted split | 6 | 2.135 | 25.578 | 29.246 | 16 | 0 |
| Hosted batch | 6 | 9.069 | 49.564 | 56.974 | 15 | 0 |
| Local shared | 2 | 10.210 | 18.316 | 27.030 | 17 | 0 |
| Local split | 6 | 4.751 | 14.549 | 15.701 | 18 | 0 |
| Local batch | 6 | 5.627 | 17.451 | 20.588 | 18 | 0 |

Replay had zero timing reviews. The local split and batch policies passed all 36 delivery gates. The hosted split policy missed inbox and ACK in batch 6. Hosted batch missed ACK in batches 2 and 6 and inbox in batch 6. Overall, split and batch passed 67/72 delivery gates, 24/24 status median gates and 24/24 status p95 gates. Strict verification exited 1 with those five delivery reviews. Untreated shared controls are separate.

The [39 individual release exceptions](https://github.com/Alex-Pennington/mARScom-audit/blob/9ba1e727ba93b872a640b9ba86ef4ff875a1948a/phase28/evidence/release-exceptions.csv) include isolated samples in passing batches. The longest priority O ACK observation occurred on hosted shared batch 6, trial 20. Enqueue took 0.553 ms, inbox 374.370 ms and ACK 375.505 ms. Hosted split batch 6, trial 13 reached inbox at 26.506 ms but took 259.331 ms to observe ACK. These cases locate the delay at different points in delivery.

## What changed on slow messages

Each row compares an individual priority O observation above the corresponding p95 reference with the median of within-limit observations for that metric in the same diagnostic batch. Each delta is the median of those differences in milliseconds. One message can appear in more than one row. Individual exceptions are descriptive and do not determine release qualification.

| Milestone | Above / 900 | Matched | Elapsed Δ | Commit Δ | WAL Δ | Wait in WAL Δ | Worker wait Δ | Client wait Δ | Gap Δ | Observation Δ |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| enqueue | 9 | 9 | 13.115 | 12.814 | 12.802 | 0.191 | 0.191 | -0.058 | 0.002 | 0.033 |
| inbox | 23 | 23 | 38.566 | 15.872 | 11.148 | -0.025 | 0.039 | 0.165 | 4.998 | 0.158 |
| frame_ack | 24 | 24 | 44.066 | 24.270 | 20.967 | -0.381 | -0.392 | 0.128 | 10.372 | 0.133 |

The path includes only commits through the named milestone. Gaps cover the intervals before the first measured core lock and between one commit ending and the next lock attempt. Observation runs from the final relevant commit to the client seeing the result. Worker runnable wait covers the measured lock and transaction scopes. Client wait spans the request through observation. The WAL sync interval falls inside COMMIT, and waits overlap these intervals. Adding the columns would double count time.

Twenty-eight distinct priority O messages exceeded a diagnostic reference, 25 hosted and three local. Enqueue commit was the longest interval for eight of nine slow enqueues. Receiver commit led nine of 23 slow inbox observations. The gap before the receiver lock led eight more.

For the 24 slow ACK observations, the longest interval was a commit in 12 cases (seven receiver, four enqueue and one ACK), a gap in 11 (eight before receiver and three before ACK), and client observation in one. Compared with passing messages, median additional WAL time was 20.967 ms while median measured worker runnable delay was 0.392 ms lower. Worker counters cover only the lock and transaction scopes. Delays during modem handoff or before a worker reaches the lock can fall outside these counters.

## Commit timing across all four priorities

Each row includes 600 transactions per commit site. The first three timings are p95 in milliseconds. The next three columns count commits taking at least 5 ms, a diagnostic cutoff. The last column counts distinct priority O messages above at least one delivery reference.

| Host and policy | Enqueue | Receiver | ACK | Slow enqueue | Slow receiver | Slow ACK | O exceptions / 150 |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Hosted shared | 3.502 | 3.720 | 3.256 | 18 | 17 | 13 | 12 |
| Hosted split | 0.633 | 0.429 | 1.056 | 7 | 4 | 0 | 1 |
| Hosted batch | 3.492 | 3.991 | 2.692 | 25 | 24 | 11 | 12 |
| Local shared | 4.857 | 4.986 | 4.479 | 29 | 30 | 25 | 2 |
| Local split | 1.649 | 1.503 | 2.043 | 3 | 1 | 1 | 0 |
| Local batch | 2.474 | 1.677 | 2.172 | 10 | 6 | 4 | 1 |

### Four priority O examples

* **Receiver sync.** Hosted shared batch 1, trial 12 reached ACK at 382.752 ms. Receiver COMMIT took 364.194 ms, including 364.004 ms in WAL sync with 0.896 ms of runnable wait.
* **ACK overlap.** Hosted shared batch 3, trial 24 had a 1.701 ms receiver commit. The client saw inbox at 124.449 ms, after the entire 114.398 ms ACK commit. The ACK WAL sync took 114.294 ms with zero recorded runnable wait. This timing overlap does not establish which resource delayed the reader.
* **Scheduler delay.** Local batch 6, trial 25 recorded 7.596 ms of runnable delay inside a 9.756 ms enqueue WAL sync. Enqueue reached 10.543 ms but ACK arrived within its reference at 23.597 ms.
* **Unmeasured handoff.** Hosted shared batch 4, trial 5 took 316.061 ms to observe ACK. The gap before the receiver lock accounted for 304.592 ms. Receiver COMMIT took 0.499 ms.

Keep FULL durability. Trace sender dispatch, modem queue, receive callbacks and worker scheduling between commit and lock attempts alongside the existing commit counters. A long WAL syscall includes kernel and scheduling time and cannot identify a physical disk fault.

## Verification and bench boundary

All 418 Phase 1 outcomes matched across 17 profiles. Replay p95 was 0.568 ms for fresh status, 2.548 ms for enqueue, 10.088 ms for inbox and 15.049 ms for ACK. Both standalone Network tests, 73 native tests and five simulated browser scenarios passed, including protected-send refusal, round trip, grant revocation, relay and protected traffic. Layer boundaries, API bindings, 47 guide pages, scanner, controller, SIS, service plans, queue rollback and concurrent reader checks passed. Five additional tests covered timing partitions, identity, nesting, late ACK visibility and overlapping observation.

The paired sources remain [Apps df6e9ad](https://github.com/Alex-Pennington/mARScom-apps/commit/df6e9ad72dd582b82190f712194af9ceb88db048) and [Network 6556be4](https://github.com/Alex-Pennington/mARScom-network/commit/6556be41e62cd5f164dd2ad51f503a979278d738). The local release executable matches the Phase 27 SHA-256. No product, durability or scheduling defaults changed. The [bench T0 report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7856650206) covers independent tuner, guide, review, revision and station dry-run concerns. The five simulated scenarios here do not clear those blockers. No station action was requested.

Run `bash verify-phase28.sh release28` with a new directory to verify the pins, replay and archived results. Use `PHASE28_STRICT=1` to enforce timing reviews and `PHASE28_FULL=1` to rerun the software suite. The [delivery workflow](../../.github/workflows/delivery.yml) rebuilds and reruns the live timing comparison.
