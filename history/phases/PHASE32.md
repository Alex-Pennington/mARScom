# Phase 32 · Timing reviews and background throughput

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Raw data and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/e2b09e7058b24e1541471fd1d3301a04fb602903/phase32) · [Two CPUs](https://github.com/Alex-Pennington/mARScom/actions/runs/50428366196) · [Three and four CPUs](https://github.com/Alex-Pennington/mARScom/actions/runs/50428809823) · [Bench](https://github.com/Alex-Pennington/mARScom/issues/1)

Keep Network #6 open. Separating competing writers from foreground CPUs removed all 30 observed hosted status misses in the alternative placements. Local runs still produced timing reviews. Use a measured placement per host and retain the original limits. No production service policy changes automatically.

## Revisiting all 21 reviews

The [per-trial reconstruction](https://github.com/Alex-Pennington/mARScom-audit/blob/e2b09e7058b24e1541471fd1d3301a04fb602903/phase32/evidence/exceptions.json) matches all Phase 31 reviews. Seventeen were idle status p95 misses on hosted workers where both foreground CPUs also carried competing writers. Reserve allowed the foreground onto the writer CPU and missed one local status check. Compact accounted for three reviews in a single local batch. Status, enqueue and inbox crossed their limits. One slow inbox trial spent 18.267 ms at enqueue. Another took 21.054 ms between enqueue and inbox observation. The evidence does not identify a unique hardware cause.

The two comparisons rotate layouts in eight balanced blocks on each of three runs. Each batch opens 100 fresh status connections and sends 25 rounds of four precedences. Each row contributes eight checks per metric on each run. Delivery uses priority O. Thresholds, requests, retry behavior, SQLite durability and API code are unchanged.

| Comparison | Shared idle | Reserve | Compact | Compact idle | Split 3 | Split 4 |
|---|---:|---:|---:|---:|---:|---:|
| Two CPUs, hosted twice | 64/80 | 80/80 | 80/80 | 80/80 | — | — |
| Two CPUs, local | 37/40 | 38/40 | 38/40 | 37/40 | — | — |
| Wider, hosted twice | 66/80 | — | — | 80/80 | 80/80 | 80/80 |
| Wider, local | 40/40 | — | — | 40/40 | 34/40 | 39/40 |

913 of 960 timing decisions passed. The four hosted runs missed 30 of 32 shared idle status p95 checks. All 480 hosted alternatives passed. The local two-CPU run missed four status, one enqueue, one inbox and four ACK checks across placements. The wider local run missed three status, one enqueue, one inbox and two ACK checks. No CPU quota throttling was reported. A separate replay priority P enqueue p95 was 18.437 ms against 11.793 ms, bringing strict reviews to 48. The larger test matrix precludes comparing counts directly to Phase 31.

For deferrable work on two CPUs, try compact and compact-idle against both latency and progress limits. For three CPUs, split3 places one foreground CPU apart from two individual writer CPUs. Use split for two foreground and two writer CPUs when available and qualify locally. A successful hosted result cannot clear a local miss.

## Throughput cost

The two writers independently process 64 KiB buffers for about 20 ms, then overwrite a temporary block and call fdatasync. The table uses completed operations divided by elapsed time during the release fixture, including setup and shutdown. CPU MiB/s counts bytes processed in memory. A writer sharing a CPU can finish fewer iterations per cycle even when its sync rate stays high.

| Two CPU run | Compact idle syncs/s | CPU MiB/s | Sync change vs compact | CPU change vs compact | Sync change vs idle | CPU change vs idle |
|---|---:|---:|---:|---:|---:|---:|
| Hosted 1 | 85.62 | 1762.99 | −7.06% | +0.35% | −13.55% | −43.80% |
| Hosted 2 | 83.98 | 1654.55 | −7.09% | −0.17% | −13.33% | −34.83% |
| Local | 66.03 | 1204.98 | −20.92% | −4.31% | −26.95% | −31.44% |

Hosted split3 delivered 99.41 and 99.69 syncs/s with 3449.82 and 3463.70 CPU MiB/s. It recovered background throughput at the cost of six local reviews. Separate writer CPUs reduced that to one local status review.

The [selection tool](https://github.com/Alex-Pennington/mARScom-audit/blob/e2b09e7058b24e1541471fd1d3301a04fb602903/phase32/qualify.py) accepts optional minimum rates for both syncs/s and CPU MiB/s. Use a full crossover from the target software host. Published rates describe this synthetic workload. Do not apply idle scheduling to station controls, safety services, lock holders required by foreground work or any job that cannot tolerate starvation.

## Verification

All 418 outcomes matched across 17 Phase 1 profiles. Release replay p95 values in ms were 0.743 status, 5.368 enqueue, 15.269 inbox and 17.859 frame ACK. Native layers, API, 47 guide pages, scanner, controller and SIS contracts passed. Both standalone Network tests and the queue, rollback, worker, status and reader checks passed. All five simulated browser scenarios passed, covering refusal, two-way messaging, kiosk grants, relay and protected traffic.

The initial native run failed a requeue assertion. Dispatch could increment the attempt count before the test read the reset. [Network 7fc4008](https://github.com/Alex-Pennington/mARScom-network/commit/7fc4008890a1d983450c3761a83bff8e629d77d1) holds EMCON during inspection, then lifts it and verifies dispatch. The updated test passed twice independently and in the full 73-test rerun. Only test source changed. Local timing reused the previous release executable and hosted jobs rebuilt that same production source.

Run `bash verify-phase32.sh release32` on Linux with an unused destination. PHASE32_FULL=1 adds live software suites. PHASE32_STRICT=1 rejects any timing review. Evidence verification and strict timing qualification are separate.

## Station and bench

The [mARScom harness](../../STATIONS.md) now shares the paired release with the fresh deployment path. Independent assemblies, including a fresh download of all eight children, reproduced both commit IDs. Enforcing explicit ownership for all 311 station test and fixture paths preserved these IDs. The index CI rebuilds the pair, checks source equivalence and exercises the mocked fresh gate. The full software run uses this station checkout. Actual offline Git bundles matched. Seven changed receipt fields were rejected individually. The assembled appliance sources matched the verified build. Hardware and station deployment remain with the bench agent in issue 1.
