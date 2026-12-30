# Phase 20 · Shared-host request traces

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Trace analysis](https://github.com/Alex-Pennington/mARScom-audit/tree/25bf15b2d5574f14b8afd90d9ba7246296006b08/phase20) · [Measurements](https://github.com/Alex-Pennington/mARScom-audit/tree/25bf15b2d5574f14b8afd90d9ba7246296006b08/phase20/evidence) · [Release verifier](verify-phase20.sh)

**Network #6 remains open.** This release adds diagnostic tools to Audit and keeps Phase 19 production code, SQLite durability, polling and timing thresholds unchanged. Storage timing runs now take an exclusive lock against cooperating builds and simulations.

## What delayed requests

The disposable build matched each API request to its own server handler. These are individual diagnostic observations, separate from qualification. Scheduler wait can occur inside SQL, locks and I/O calls.

| ACP127-O group / trial | Inbox elapsed | Observed delay |
| --- | ---: | --- |
| Poll probe 2 / 13 | 21.345 ms | 13.851 ms between connection completion and worker handoff across calls |
| Poll probe 3 / 5 | 20.662 ms | 14.148 ms acquiring core locks |
| First trace 2 / 25 | 55.906 ms | 17.150 ms in SQLite, including 8.950 ms in sync |
| First trace 3 / 23 | 162.134 ms | 71.466 ms between API calls |

The longest measured 2 ms poll sleep stretched to 12.961 ms with 10.878 ms of runnable wait. The long gap in the first trace was measured separately. Its cause is uncertain.

## Qualification

| Uninstrumented storage controls | CPU only | Same disk | Worst inbox p95 | Throttle increments |
| --- | ---: | ---: | ---: | ---: |
| Overlapping browser simulation | 11/18 | 9/18 | 86.571 ms | 20 |
| After simulator exit | 18/18 | 18/18 | 19.675 ms | 0 |

The first window waited 38 seconds for three available CPU equivalents. Load rose again after admission. The throttle counts span timing and subsequent diagnostic collection. The comparison supports keeping latency checks separate from background simulations. It does not prove which resource caused an individual miss. Both runs use one shared filesystem. These are software controls, separate from the two-volume bench comparison.

## Status latency

Each cell shows median batch p95 in ms and batches within both status thresholds. Each batch contains 100 calls. The p95 review threshold is 1.946 ms.

| Workload | New connection per call | Reused connection |
| --- | ---: | ---: |
| Simulator running | 1.117 · 4/4 | 0.655 · 3/4 |
| Simulator and writer | 5.271 · 0/4 | 0.663 · 4/4 |
| After simulation | 0.698 · 4/4 | 0.396 · 4/4 |
| After simulation with writer | 3.412 · 0/4 | 0.303 · 4/4 |

The writer shares CPU 1 with the clients and servers. The repeated difference implicates the per-connection path under load, including worker creation and scheduling. Reuse also removes TCP setup and teardown, so this comparison cannot isolate thread creation alone. Reuse is experimental. Production clients and release gates still use fresh connections.

## Release checks

The live Phase 1 network replay matched all 418 outcomes in 17 profiles. ACP127-O p95 was 2.339 ms to enqueue, 8.194 ms to inbox and 10.200 ms to ACK. Status p95 was 0.735 ms in that replay. All 73 native tests, four queue tests, dispatch rollback and five simulated browser cases passed. Verification covered layer dependencies, API bindings, 47 guide pages, station control, scanner and SIS.

Run `bash verify-phase20.sh release20` with the [workflow dependencies](../../.github/workflows/performance.yml). See the [diagnostic procedure](https://github.com/Alex-Pennington/mARScom-audit/tree/25bf15b2d5574f14b8afd90d9ba7246296006b08/phase20#reproduce) for a fresh measurement. Normal verification checks evidence integrity and functional results. Strict timing qualification failed. No hardware tests were performed.
