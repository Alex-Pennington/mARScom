# Phase 17 · SQLite WAL and storage contention

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Bench agent handoff](STORAGE-RUNNER.md) · [Trace and evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/009691c41238fdc28890c95feb24c4ddc63fcf6f/phase17) · [Verify](verify-phase17.sh)

**Independent storage comparison completed. Strict timing qualification failed at 53/54.** The [decision table](https://github.com/Alex-Pennington/mARScom-audit/blob/009691c41238fdc28890c95feb24c4ddc63fcf6f/phase17/evidence/independent/decisions.csv) and [diagnostic summary](https://github.com/Alex-Pennington/mARScom-audit/blob/009691c41238fdc28890c95feb24c4ddc63fcf6f/phase17/evidence/independent/storage-summary.json) publish the verified results without machine identifiers or raw private logs. All four original file checksums matched. Regenerating the summary reproduced it byte for byte. Collection exited 0 and strict reporting exited 1.

| Writer placement | Enqueue | Inbox | Frame ACK | Checks passed |
| --- | ---: | ---: | ---: | ---: |
| CPU only | 3.691 / 3.956 | 17.182 / 21.106 | 18.650 / 22.326 | 17/18 |
| Same disk | 3.915 / 4.121 | 15.987 / 20.775 | 17.880 / 22.030 | 18/18 |
| Separate disk | 3.744 / 4.598 | 16.920 / 18.121 | 18.324 / 19.416 | 18/18 |

Times are median / worst batch p95 in milliseconds. Both databases and WALs stayed on the primary NVMe. Moving the writer to a separate SATA SSD reduced worst inbox and ACK p95 by 12.8% and 11.9%. Both medians increased slightly. Independent storage remains optional. The two drives have different performance characteristics.

The final CPU-only batch was the sole miss. Its O inbox p95 was 21.105891 ms against 20.819561 ms. Enqueue for that observation took 1.776373 ms. Across all conditions, 35 of the 36 slowest two O inbox deliveries per batch fell within trials 16–22. This is a retrospective finding. The traces came from separate batches and cannot identify the cause of the failed observation.

The application and network code remain pinned to [Phase 16](PHASE16.md). The benchmark keeps the pair on CPUs 0 and 1, runs a hashing worker on CPU 2 and compares that workload with the same worker syncing a 64 KiB file after each 20 ms hashing interval. Each condition gets six uninstrumented batches. A separate pass traces fdatasync calls only on the two station WAL files, along with the competing writer and scheduler waits. No threshold or durability setting changed.

## Verification

All 73 native tests and four queue checks passed. The application workflow matched its reference byte for byte. All five simulated browser cases passed, covering refusal without a controller, bidirectional delivery, EMCON revocation, routing through a third station and protected traffic. The clean assembly matched the tested tree. Historical verification checked 117 profiles, 11 binary hashes, API bindings, 47 guide pages, layer rules, station control, scanner and SIS.

Run `bash verify-phase17.sh release17` from a clean index checkout with the [workflow dependencies](../../.github/workflows/performance.yml). This checks the archived controls, contracts, baselines and test evidence. Use the [runner instructions](STORAGE-RUNNER.md) for the live two-volume experiment. The bench agent retains control of all lab work.

## Single-volume results

| ACP127-O | CPU only, median p95 | Same disk, median p95 | CPU only passes | Same disk passes |
| --- | ---: | ---: | ---: | ---: |
| Enqueue | 3.47 ms | 5.10 ms | 5/6 | 5/6 |
| Inbox | 14.11 ms | 16.25 ms | 5/6 | 4/6 |
| Frame ACK | 15.95 ms | 24.88 ms | 5/6 | 5/6 |

The same-disk condition passed 14/18 checks, compared with 15/18 for hashing alone. No cgroup CPU throttling was recorded. In the same-disk diagnostic, 140 of 1,753 WAL flushes overlapped the competing writer's sync. Those flushes measured 11.72 ms at p95, compared with 2.49 ms for the others. Long flushes have more opportunity to overlap. The comparison shows an association and cannot identify the disk as the sole cause. The slowest uninstrumented batch occurred with hashing alone.

The independent baseline replay matched all 418 outcomes across 17 profiles with no timing reviews. O p95 was 4.63 ms for enqueue, 16.42 ms for inbox and 18.29 ms for ACK.
