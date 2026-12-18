# Phase 5 · Network extraction

[Network source](https://github.com/Alex-Pennington/mARScom-network/tree/730857ecd998bf0bbda4864ed631f9a1e559637b) · [Test and ownership map](https://github.com/Alex-Pennington/mARScom-network/blob/730857ecd998bf0bbda4864ed631f9a1e559637b/README.md) · [Release verifier](verify-phase5.sh)

The network child now supplies routing, net control, service and channel selection, forwarding, queue handling, retries, expiry and receipt policy. The [Phase 4 release](PHASE4.md) supplies the station and all earlier pins. The two original repos remain read-only inputs.

## Boundaries

| Owner | What crosses the boundary |
|---|---|
| Network | The C++17 library resolves routes through address-book and channel lookups. It supplies the SQLite queue, frame and multipart code, modem adapters and both SIS clients. |
| Link | The 5066 node and SIS server accept requests. A node confirmation alone cannot prove receiver storage or an operator receipt. |
| Station | The controller chooses and authorizes radio use. Operator traffic uses SAP 13 and automatic traffic uses SAP 14 on per-service sockets. Ambiguous results require reconciliation before a retry. |
| Application host | The network child supplies 14 sections of Core, Ops, API and BBS code at assembly time. Phoenix still provides the surrounding application and runs the dispatch loop. The shared Store remains the only persistence path for message state. The Apps extraction must preserve atomic transitions. |

The [file list](https://github.com/Alex-Pennington/mARScom-network/blob/730857ecd998bf0bbda4864ed631f9a1e559637b/verification/files.txt) and [region map](https://github.com/Alex-Pennington/mARScom-network/blob/730857ecd998bf0bbda4864ed631f9a1e559637b/host/regions.json) identify every replacement. Route resolution now also accepts callbacks so standalone tests can exercise policy without a running station. Three test sources declare their algorithm dependency explicitly. The verified Phoenix tree is `924d9d750964df08468296f2496e8db4da81248a`.

## Verification

* Phase 2 checks cover native dependencies, the 186-command API, 47 guide pages, controller and scanner operations, and 11 SIS vectors. All seven contract unit tests passed.
* [Functional checks](https://github.com/Alex-Pennington/mARScom-network/blob/730857ecd998bf0bbda4864ed631f9a1e559637b/verification/functional.csv) passed in both standalone tests, all 30 selected Phoenix checks and all 27 Python SIS server tests. These include route failover, retry and restart, late replies, rejection and disconnection, EMCON, multipart recovery, receipt matching and the live local API.
* The [Phase 1 runner](https://github.com/Alex-Pennington/mARScom-audit/tree/866fc71b1bbe9be2492261bf0d712834c1f22abe) exercised two temporary Phoenix stations and the extracted link binaries. Each series covers 100 status requests, 100 ACP 127 messages across Z/O/P/R with enqueue, inbox and frame ACK observations, six direct SIS deliveries with inbox and ACK observations, and six seeded ARQ trials. Each 10% loss trial lost one frame and retransmitted once.
* The verifier also checks archived Phase 3 evidence against Phase 1. The fresh timing runs cover the 17 network and ARQ profiles. DSP, ALE and physical radios are outside this timing comparison.

[First comparison during compilation](https://github.com/Alex-Pennington/mARScom-network/blob/730857ecd998bf0bbda4864ed631f9a1e559637b/verification/concurrent/comparison.csv) · [Repeat after testing](https://github.com/Alex-Pennington/mARScom-network/blob/730857ecd998bf0bbda4864ed631f9a1e559637b/verification/results/comparison.csv)

Both series matched all 418 baseline outcomes using identical candidate binaries. Durations below are medians in milliseconds. The loopback ranges span the four precedence medians.

| Measurement | Phase 1 | Phase 5 during compilation | Phase 5 after testing |
|---|---:|---:|---:|
| Status | 0.515 | 0.586 | 0.387 |
| Enqueue | 2.95–4.11 | 2.93–3.45 | 2.15–2.42 |
| Loopback inbox | 60.85–63.92 | 43.26–45.62 | 96.54–97.15 |
| Loopback frame ACK | 101.52–102.44 | 101.50–102.66 | 101.28–102.20 |
| Direct SIS inbox | 1639.82 | 1637.02 | 1657.04 |
| Direct SIS frame ACK | 2538.53 | 2542.12 | 2540.70 |
| ARQ without loss | 4122.66 | 4122.86 | 4122.11 |
| ARQ with 10% loss | 5235.58 | 5238.12 | 5241.79 |

Status p95 rose from 0.76 ms to 2.62 ms during compilation and fell to 0.66 ms in the repeat. Loopback inbox medians moved from 28–30% below baseline to 51–59% above it. The dispatch loop sleeps 100 ms between ticks, so the relative timing of the two stations is a possible contributor. The measurements do not isolate the cause.

A [400-message control](phase5-loopback.csv) compared the previous Phase 3 appliance binary with the network build on the same host and fixtures. In previous / network / network / previous order, the 100-message inbox medians were 84.72 / 93.91 / 79.01 / 81.54 ms. Frame ACK medians ranged from 101.81 to 102.67 ms. Inbox timing varied in both builds. Keep inbox latency open for controlled profiling before claiming performance parity. To repeat after a timed build, run `python3 -B compare-phase5.py ../time-network /path/to/previous/appliance-core` with the previous executable from the [Phase 3 manifest](https://github.com/Alex-Pennington/mARScom-audit/blob/866fc71b1bbe9be2492261bf0d712834c1f22abe/phase3/repeat/manifest.json).

Treat timing differences as observations. Six SIS deliveries and three trials per loss profile cannot establish tail latency. The simulator measures direct TCP SIS. The Unix controller adapter has functional coverage with a fake controller. Production controller latency, on-air delivery, operator QSL timing and mixed-precedence saturation with lock contention remain unmeasured.

## Reproduce

Use the [Phase 4 prerequisites](PHASE4.md#reproduce-offline-checks) plus SQLite, OpenSSL, Expat and zlib development files for the host. Choose one command from the index checkout with a fresh destination. GitHub access is needed for the source downloads.

```sh
# Check pins, assembly, contracts and both archived network runs
sh verify-phase5.sh ../check-network
# Also build the network library and host, then run functional tests
PHASE5_BUILD=1 sh verify-phase5.sh ../build-network
# Also build the link simulators and collect another run in network-results/
PHASE5_TIME=1 sh verify-phase5.sh ../time-network
```

The scripts use synthetic traffic and local sockets. They do not install services or key a radio. To return to the previous assembly, use the [Phase 4 verifier](verify-phase4.sh) with a fresh destination.
