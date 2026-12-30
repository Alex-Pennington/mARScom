# Phase 48 · Gangleri WAL flushes and scheduler delay

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Bench return](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7886653876) · [Derived evidence](https://github.com/Alex-Pennington/mARScom-audit/blob/d6a4f9d19d88c9dc67fa626236621776037d61c5/phase48/evidence/gangleri.json) · [Verifier and method](https://github.com/Alex-Pennington/mARScom-audit/tree/d6a4f9d19d88c9dc67fa626236621776037d61c5/phase48)

**Keep Network #6 open. Reject idle writer priority as a fix.** Both CPU-isolated Gangleri passes failed. The strongest evidence points to long SQLite WAL sync calls. The previous [12 misses](PHASE47.md#gangleri-service-isolation) had no per-call traces, so we cannot assign individual causes retrospectively.

## Release qualification

Tyr-lead ran [confirm48.sh](confirm48.sh) with the Phase 47 executable, foreground CPUs 2–3 and two unpaced writers on 0–1. Only the synthetic writers requested idle I/O priority. Application code, SQLite durability and [limits](CONFIRM46.md#batch-limits-and-misses) stayed unchanged. We checked five SHA-256 hashes, matched the reported executable digest across records, rescored all observations and reproduced exit 1.

| Pass | Batch checks passed | Status calls passed | Peak status ms | Worst O enqueue p95 ms | O inbox | O ACK | P enqueue |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | 182/192 | 3,200/3,200 | 0.365 | 15.843 | 57.447 | 61.028 | 16.689 |
| 2 | 184/192 | 3,200/3,200 | 0.318 | 38.615 | 200.723 | 201.667 | 39.596 |

Pass 1 batch 6 missed inbox and ACK. Batches 17 and 22 in pass 1 and 13 and 18 in pass 2 missed all four delivery gates. The 18 misses compare with 12 in the previous window. The windows ran at different times. A passing batch included a 366 ms competing writer operation, so a batch maximum alone cannot identify affected deliveries.

The log shows one initial isolation snapshot and 17 periodic samples. All ten tracked services stayed on CPUs 4–5 and returned to 0–5 with identical PIDs and restart counts. Tyr-lead confirmed the safety timer was cancelled and reported a transient on-demand timedated service that subsequently exited.

## Separate diagnostic comparison

The 32 alternating pairs recorded 6,400 deliveries. Default and idle each missed four delivery gates in one batch and passed every status call. The table compares median time in and outside the union of WAL sync intervals for the p95 observation of each batch. Each row pools 62 passing and two failing ranks across both policies. All times are milliseconds.

| Metric | Passing WAL | Failing WAL | Passing outside | Failing outside |
|---|---:|---:|---:|---:|
| O enqueue | 3.756 | 18.608 | 0.406 | 0.438 |
| P enqueue | 3.853 | 53.744 | 0.419 | 0.469 |
| O inbox | 13.217 | 53.681 | 1.443 | 1.479 |
| O ACK | 15.282 | 56.492 | 1.562 | 1.578 |

WAL syncs covered 96.94–99.42% of the eight failed observations. Some share a message. The largest runnable wait around a contributing sync was 0.010569 ms. Client runnable wait through ACK peaked at 0.130487 ms among those observations. The longest interval for default inbox and ACK was an unclassified receiver WAL sync. Idle inbox and ACK were dominated by sender insertion. Main database syncs contributed no observed overlap.

The default P enqueue rank spent 82.688 ms in a single WAL sync against an 11.793427 ms end-to-end limit. Eliminating all other handler work would still miss. Keep durable commits and default writer settings. The next discriminating test would hold the database and WAL on the same device while moving only the competing writes to an independent durable device. Confirm inventory through [issue #1](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7886697295) first. Sync wall time alone cannot distinguish filesystem, device and competing I/O effects.

## Regression checks

[VM evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/d6a4f9d19d88c9dc67fa626236621776037d61c5/phase48/evidence) includes 418 matching baseline outcomes across 17 profiles with no timing reviews. Layer, API, guide (47 pages), station, scanner and SIS checks passed, along with three Network tests. All five simulated browser cases passed, covering controller refusal, protected traffic, round trip, kiosk authorization and relay.

The VM candidate failed separately with 17 and 5 batch misses and 34 and 24 individual status misses. In its paired diagnostic, default versus idle recorded 21 versus 8 delivery misses and 19 versus 37 individual status misses. The VM result did not predict a reliable benefit on Gangleri.
