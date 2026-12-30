# Phase 42 · Status locks, SQLite cursor work and BBS startup

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Audit and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/625aafdb0c57eeac2b24c9121a58b27615b215ff/phase42) · [Matched calls and delivery windows](https://github.com/Alex-Pennington/mARScom-audit/blob/625aafdb0c57eeac2b24c9121a58b27615b215ff/phase42/evidence/calls.json) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50525280624)

**Qualification failed. Keep Network #6 open.** The two stations in one loopback process share a BBS registry lock. Constructing station B's engine delayed station A's first status reply in two diagnostic runs. All seven direct release misses occurred after the first poll. Removing this startup dependency alone would leave the later spikes unexplained.

## Startup and lock evidence

Each of 192 BBS engine constructions finished before its own station's first measured readiness request. The [registry lookup](https://github.com/Alex-Pennington/mARScom-apps/blob/7c7c1b05f404401d91ea33097645703f04dd8446/appliance/src/bbs.cpp.in) holds the process-wide mutex while constructing a missing engine. The API for A can already be serving requests while B starts.

| A readiness handler | Overlap with B construction | A registry acquisition | Minimum acquisition overlap | Acquisition CPU |
|---|---:|---:|---:|---:|
| Local original batch 15 | 6.854 ms | 5.071 ms | 4.601 ms | 0.016 ms |
| Hosted repeat direct batch 1 | 22.575 ms | 22.177 ms | 21.947 ms | 0.006 ms |

These were the only two overlaps in 96 pairs. Both recorded zero runnable wait around registry acquisition. The lower bound subtracts the part of A's handler outside B construction from acquisition time. The evidence supports blocking on the shared registry during startup. Separate station processes do not share this mutex. Readiness uses the original client in both arms.

## Where the remaining time went

The probe matched 9,600 post-readiness calls plus 192 readiness replies. It recorded acquisition and hold intervals for six sites and separate SQLite step, reset, clear and column costs. These calls include instrumentation overhead and run separately from release measurements.

| Local probe, 3,264 calls | Median µs | p95 µs | Peak µs |
|---|---:|---:|---:|
| Sum of lock acquisition intervals | 0.300 | 0.651 | 5,071.951 |
| SQLite reset | 4.817 | 7.011 | 872.468 |
| Clear bindings | 0.271 | 0.360 | 58.770 |
| Column access | 0.752 | 1.031 | 3,476.202 |

- **Status and counts.** Local acquisition peaked at 0.38 and 1.01 µs respectively. Their hold times overlap. In local direct batch 1 poll 65, receipt counting took 17.744 ms, including 17.494 ms of thread CPU. The long hold included the query itself.
- **Usage.** Part-request acquisition reached 2.033 ms in local original batch 5 poll 31. The surrounding CPU interval was 2.034 ms with 0.030 ms runnable wait. That observation does not establish a blocked mutex. Settings and auto lock acquisition peaked locally at 30.73 and 0.35 µs.
- **Cursor work.** Among 57 slow diagnostic replies, acquisition consumed over half the handler on three, column reads on one and reset on none. Local original batch 13 poll 78 spent 3.475 ms in status-head column calls with 3.343 ms thread CPU. The fixture has empty queues. Column timing covers SQLite accessors and excludes string copies and JSON construction.

## Release checks

The application binary matched [Phase 41](PHASE41.md) byte for byte locally. Placement, workload, durability and thresholds stayed unchanged.

| Client | Calls above 1.946039 ms | Peak ms | Batch gates passed |
|---|---:|---:|---:|
| Original | 12 / 4,800 | 9.671 | 269 / 288 |
| Direct | 7 / 4,800 | 16.218 | 264 / 288 |

All 6,400 hosted release calls and every batch status gate passed. The worst local direct call was batch 6 poll 17. Phase 41 recorded nine direct misses and a 3.884 ms peak. The current lower count came with a higher peak.

All 43 missed batch gates concerned delivery, including 20 inbox, 15 frame ACK, six enqueue and two priority P enqueue checks. The largest hosted direct frame ACK p95 was 197.769 ms. Across 64 hosted windows, the median peak competing write and sync took 86.829 ms in 18 windows with misses and 52.480 ms in 46 clean windows. Locally those figures were 15.926 and 4.629 ms across six and 26 windows. A clean hosted window also reached 504.462 ms. These are competing writer samples. They cannot establish a station WAL stall or explain an individual delivery.

## Verification and next steps

All 418 outcomes matched across 17 baseline profiles with no timing reviews. Replay status p95 was 0.494 ms and priority O inbox p95 was 12.672 ms. All 73 native tests, three standalone Network suites, 26 audit tests, the synthetic lock control, contracts, API, 47 guide pages, controller, scanner, SIS and five simulated browser cases passed.

The simulation used the offline controller 6ca0f486 with the Phase 40 performance core. The bench subsequently published [its next station pair](https://github.com/Alex-Pennington/mARScom/commit/5d01291). Phase 42 preserves that receipt. All e17 and T6 work remains with the bench through [issue #1](https://github.com/Alex-Pennington/mARScom/issues/1).

Next test per-core BBS initialization against simultaneous lookup, shutdown and constructor failure. Separately correlate receipt query work and individual delivery commits with sync and scheduling delays under writer load. Keep the existing safety and durability settings.

Run `bash verify-phase42.sh release42` from the index in a fresh destination. Normal CI checks the archive and reports qualification. PHASE42_FULL=1 adds live software checks. PHASE42_CANDIDATE=1 enforces direct and replay gates. PHASE42_STRICT=1 adds the original client. Both timing modes exit 1.
