# Phase 18 · BBS scan and inbox latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50375651697) · [Audit and traces](https://github.com/Alex-Pennington/mARScom-audit/tree/7f12cf2f94bb083028ee6eee0a314f909b45cae9/phase18)

## Findings

The verified [Phase 17 comparison](PHASE17.md) passed 53/54 checks. Both disk placements passed 18/18. The final CPU-only batch exceeded the inbox threshold by 0.286 ms. Of the two slowest O inbox observations in each batch, 35/36 occurred in trials 16–22.

The periodic BBS scan wrote a durable marker for each new inbound message even when automatic processing was off. The receiver shared its SQLite database with that scanner. Phase 18 batches passive markers and the scan cursor into one transaction. It still requires durable individual claims before actions, including machine commands, refusals, QSLs and routing. A failure writing the cursor rolls back the passive markers and allows a retry. The change preserves WAL, FULL synchronization, ACK semantics, polling and all thresholds.

## Release pins

Deploy [Network bbf4f77](https://github.com/Alex-Pennington/mARScom-network/commit/bbf4f77426e4cad7881f52ea08663429059b05b3) and [Apps a46aec7](https://github.com/Alex-Pennington/mARScom-apps/commit/a46aec73944b758eef532647640dda22bcf453a0) together. [Audit](https://github.com/Alex-Pennington/mARScom-audit/tree/7f12cf2f94bb083028ee6eee0a314f909b45cae9/phase18) includes the timing observations, trace analysis and evidence checks. Other layers carry forward from Phase 17.

Use `bash verify-phase18.sh release18` in the index checkout with the [workflow dependencies](.github/workflows/performance.yml). The [comparison workflow](.github/workflows/scan.yml) builds and compares both releases. The [assembly](scan-assembly.sh) pins its measurement code independently of the later release evidence.

## Bench follow-up

The bench agent owns lab work. When idle, repeat the original two-disk crossover with the same directories and settings. Use the [storage procedure](STORAGE-RUNNER.md) with `bash prepare-inbox.sh storage18` and `cd storage18` in place of the Phase 17 preparation commands. Keep the original evidence intact. Return the new JSON and strict status even if a gate fails. Compare both the full set of 54 decisions and the locations of the two slowest O inbox observations per batch.

## Hosted and integration results

The original six-batch gate passed 18/18 on the candidate. The previous build missed its sixth inbox check under the same comparison job. These are the worst batch p95 values in milliseconds, with no tracing active.

| O milestone | Phase 17 | Phase 18 | Limit |
| --- | ---: | ---: | ---: |
| Enqueue | 2.70 | 3.48 | 9.31 |
| Inbox | 24.25 | 10.97 | 20.82 |
| Frame ACK | 26.53 | 14.31 | 27.85 |

In separate diagnostic runs, delaying the first readiness poll moved the old scanner's first marker writes from trial 18 to trials 15 and 10. Across the four traces, individual marker inserts issued 168 syncs before the change and zero afterward. Phase 18 still performs the group commit. The hosted runner did not reproduce the full strength of the independent bench cluster, so those results cannot qualify the bench.

All 73 native tests, four queue checks and five simulated browser cases passed. The application workflow matched its reference byte for byte. A clean assembly matched the tested sources. Verification covered the original profiles, binary hashes, layer boundaries, API bindings, 47 guide pages, station control, scanner and SIS.

## Remaining risk

The shared workspace still missed limits. CPU-only checks passed 13/18 and same-disk checks passed 14/18. Each passed four of six inbox checks. The worst CPU-only inbox p95 was 31.45 ms and the same-disk worst was 56.25 ms. In one same-disk batch, O trials 18 and 19 were already slow at enqueue. Other misses were outside the original cluster. The periodic passive-write burst is removed, but these results do not qualify shared-host performance. Keep Network #6 open.

## Matched timing and replay

Within the paced runs, waiting 400 ms before the first send moved the start of the previous scanner's inserts from 887–940 ms after the first send to 517–539 ms. The previous build issued 209 syncs inside those inserts across four scans. The candidate issued zero across four scans. This confirms the time-based burst and its removal. The tests do not establish that the scan caused every previous latency spike.

The independent baseline replay matched 418/418 outcomes in 17 profiles with no timing reviews. O p95 was 3.64 ms for enqueue, 14.22 ms for inbox and 18.00 ms for frame ACK.
