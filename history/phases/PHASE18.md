# Phase 18 · BBS scan and inbox latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50375651697) · [Audit and traces](https://github.com/Alex-Pennington/mARScom-audit/tree/eafb3301dbbd1392b645499cf28186c3e61a6bcf/phase18)

## Findings

The verified [Phase 17 comparison](PHASE17.md) passed 53/54 checks. Both disk placements passed 18/18. The final CPU-only batch exceeded the inbox threshold by 0.286 ms. Of the two slowest O inbox observations in each batch, 35/36 occurred in trials 16–22.

The periodic BBS scan wrote a durable marker for each new inbound message even when automatic processing was off. The receiver shared its SQLite database with that scanner. Phase 18 batches passive markers and the scan cursor into one transaction. It still requires durable individual claims before actions, including machine commands, refusals, QSLs and routing. A failure writing the cursor rolls back the passive markers and allows a retry. The change preserves WAL, FULL synchronization, ACK semantics, polling and all thresholds.

## Independent two-disk verification

**Phase 18 passed 54/54 checks in one idle-window comparison.** Phase 17 passed 53/54. Both phases kept the original 9.309444, 20.819561 and 27.851160 ms limits for enqueue, inbox and frame ACK. Each condition used six batches of 25 O deliveries, with rank 24 setting the batch p95. Both station databases and WALs stayed on the primary disk.

Worst batch p95 in milliseconds, Phase 17 → Phase 18

| Competition | Enqueue | Inbox | Frame ACK | Passed |
| --- | ---: | ---: | ---: | ---: |
| CPU only | 3.956 → 4.221 | 21.106 → 14.422 | 22.326 → 18.173 | 17 → 18 |
| Same disk | 4.121 → 5.016 | 20.775 → 16.311 | 22.030 → 17.452 | 18 → 18 |
| Separate disk | 4.598 → 4.615 | 18.121 → 15.622 | 19.416 → 16.945 | 18 → 18 |

The previous concentration did not recur. Counting the two slowest O inbox deliveries per batch, trials 16–22 accounted for 35/36 in Phase 17 and 5/36 in Phase 18. Counts by condition fell from 12, 11 and 12 to 1, 3 and 1. The slowest individual Phase 18 O inbox delivery was 17.496525 ms, CPU-only batch 5, trial 1. All 450 O inbox observations cleared the limit.

Worst inbox p95 improved by 31.7%, 21.5% and 13.8% respectively. Worst enqueue p95 rose in every condition, most on the same disk (+21.7%), with all values still under the limit. Diagnostic station WAL syncs fell from 5,226 to 4,860 (−7.0%). Individual passive insert syncs fell from 178 to zero in ordinary probes and 214 to zero in paced probes. These separate traces support the batching explanation but cannot identify the cause of a particular uninstrumented delay.

We checked all 22 checksum entries, regenerated both summaries byte for byte and independently verified 108 timing decisions and 93 comparison rows. Strict reporting exited 1 for Phase 17 and 0 for Phase 18. See the [published measurements](https://github.com/Alex-Pennington/mARScom-audit/tree/eafb3301dbbd1392b645499cf28186c3e61a6bcf/phase18/evidence/independent).

Both disk placements passed in both phases. A second disk remains optional. For confirmation in another idle window, the bench agent can repeat the [storage procedure](STORAGE-RUNNER.md) with `bash prepare-inbox.sh storage18` and `cd storage18` in place of Phase 17 preparation. Preserve each run separately.

## Release pins

Deploy [Network bbf4f77](https://github.com/Alex-Pennington/mARScom-network/commit/bbf4f77426e4cad7881f52ea08663429059b05b3) and [Apps a46aec7](https://github.com/Alex-Pennington/mARScom-apps/commit/a46aec73944b758eef532647640dda22bcf453a0) together. [Audit](https://github.com/Alex-Pennington/mARScom-audit/tree/eafb3301dbbd1392b645499cf28186c3e61a6bcf/phase18) includes the timing observations, trace analysis and evidence checks. Other layers carry forward from Phase 17.

Use `bash verify-phase18.sh release18` in the index checkout with the [workflow dependencies](../../.github/workflows/performance.yml). The [comparison workflow](../../.github/workflows/scan.yml) builds and compares both releases. The [assembly](scan-assembly.sh) pins its measurement code independently of the later release evidence.

## Hosted and integration results

The original six-batch gate passed 18/18 on the candidate. The previous build missed its sixth inbox check under the same comparison job. These are the worst batch p95 values in milliseconds, with no tracing active.

| O milestone | Phase 17 | Phase 18 | Limit |
| --- | ---: | ---: | ---: |
| Enqueue | 2.70 | 3.48 | 9.31 |
| Inbox | 24.25 | 10.97 | 20.82 |
| Frame ACK | 26.53 | 14.31 | 27.85 |

In separate diagnostic runs, delaying the first readiness poll moved the old scanner's first marker writes from trial 18 to trials 15 and 10. Across the four traces, individual marker inserts issued 168 syncs before the change and zero afterward. Phase 18 still performs the group commit. The hosted runner showed weaker clustering than the Phase 17 bench run.

All 73 native tests, four queue checks and five simulated browser cases passed. The application workflow matched its reference byte for byte. A clean assembly matched the tested sources. Verification covered the original profiles, binary hashes, layer boundaries, API bindings, 47 guide pages, station control, scanner and SIS.

## Remaining risk

The shared workspace still missed limits. CPU-only checks passed 13/18 and same-disk checks passed 14/18. Each passed four of six inbox checks. The worst CPU-only inbox p95 was 31.45 ms and the same-disk worst was 56.25 ms. In one same-disk batch, O trials 18 and 19 were already slow at enqueue. Other misses were outside the original cluster. The periodic passive-write burst is removed, but these results do not qualify shared-host performance. Keep Network #6 open.

## Matched timing and replay

Within the paced runs, waiting 400 ms before the first send moved the start of the previous scanner's inserts from 887–940 ms after the first send to 517–539 ms. The previous build issued 209 syncs inside those inserts across four scans. The candidate issued zero across four scans. This confirms the time-based burst and its removal. The tests do not establish that the scan caused every previous latency spike.

The independent baseline replay matched 418/418 outcomes in 17 profiles with no timing reviews. O p95 was 3.64 ms for enqueue, 14.22 ms for inbox and 18.00 ms for frame ACK.
