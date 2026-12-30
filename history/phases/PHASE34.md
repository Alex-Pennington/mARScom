# Phase 34 · Priority P under writer load

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Reproduction and evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/2dcbed1416e0b1bd182abffc9a8fca1d208387db/phase34) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50465127354) · [Bench](https://github.com/Alex-Pennington/mARScom/issues/1)

**Network #6 remains open.** The repeat passed 1,135 of 1,152 timing checks. All 17 misses were status p95 on overlapping CPU masks. All 192 loaded priority P enqueue checks passed. The opt-in launcher moves the five previously affected configurations to disjoint CPU layouts. Timing for the original configurations remains visible and the strict all-layout check still fails.

## The 37 prior misses

Recomputing the [Phase 33 confirmation](PHASE33.md) identified 18 status p95, ten inbox, six ACK, two O enqueue and one P enqueue misses. Shared idle accounted for 22. Reserve accounted for six, dual3-idle five, split three and compact-idle one. Inbox and ACK include earlier stages, so one message can contribute to multiple misses.

The original P exceedances occurred on hosted idle batch 7 at trials 4 and 16. They took 31.508 and 20.347 ms. With 25 samples the second largest sets p95. The same batch missed O enqueue, inbox, ACK and status limits. The [reconstruction](https://github.com/Alex-Pennington/mARScom-audit/blob/2dcbed1416e0b1bd182abffc9a8fca1d208387db/phase34/evidence/analysis.json) splits the observations at the last P exceedance.

| Peak enqueue, ms | Z | O | P | R |
|---|---:|---:|---:|---:|
| Rounds 1–16 | 28.300 | 13.292 | 31.508 | 8.957 |
| Rounds 17–25 | 2.549 | 2.547 | 2.546 | 2.345 |

The two writers had peak write and sync durations of 25.198 and 18.681 ms during delivery. The slowdown crossed precedence boundaries. Original per-request commit times were unavailable, so the observed writer peaks cannot establish which requests overlapped them. There is no evidence here for a P-specific change in admission logic.

## Repeat under load

Each of three runs used all eight layouts in eight balanced blocks. Both writers remained active for an uninstrumented release pair followed by a separate instrumented pair. The six existing gates apply only to the release. Loaded probes recorded 19,200 status requests and 4,800 priority P messages. Their timings explain possible sources of delay in this workload. They are separate from the scored requests.

| Layout | Prior misses | New misses | Worst new P enqueue p95, ms | Isolation destination |
|---|---:|---:|---:|---|
| idle | 22 | 16 | 6.753 | compact |
| reserve | 6 | 1 | 7.624 | compact |
| dual3-idle | 5 | 0 | 1.990 | dual3 |
| split | 3 | 0 | 1.873 | dual3 |
| compact-idle | 1 | 0 | 3.693 | compact |
| compact | 0 | 0 | 3.470 | compact |
| dual3 | 0 | 0 | 2.031 | dual3 |
| split3 | 0 | 0 | 2.749 | split3 |

Compact, dual3 and split3 each passed 432/432 decisions across nine runs. The remaining local reserve miss was status p95 of 3.377 ms against 1.946 ms. No quota throttling occurred. Host activity and the added diagnostic workload between release batches can vary. The count change alone does not prove a speedup.

The largest loaded P enqueue p95 was 7.624 ms against 11.793 ms. One of 4,800 release P requests took 12.650 ms on local compact. Separately, local dual3 probe batch 1 trial 12 took 35.459 ms. Work before commit took 13.549 ms, commit took 4.552 ms including 3.146 ms in WAL sync, and client observation after commit took 16.345 ms. This sample illustrates why WAL tuning alone would leave some delays unexplained. The launcher addresses CPU competition, without guaranteeing an upper bound on individual requests.

On the hosted idle layout, all 16 status p95 checks missed 1.946 ms. Worst p95 was 2.078 ms. With compact, the worst hosted p95 was 0.397 ms. Of 126 individual slow hosted idle probe calls, 16 spent at least half their duration waiting for client CPU. Client runnable delay alone cannot explain most of the slow calls. Neither hosted compact probe recorded a slow status call.

## Operating guidance

[isolated-host.sh](isolated-host.sh) is an opt-in launcher for cooperating software workloads. It replaces overlapping CPUs and idle scheduling with disjoint masks under normal scheduling. An idle, reserve or compact-idle request uses compact. A split or dual3-idle request uses dual3. An existing compact, split3 or dual3 request keeps its layout. A failed destination stops the launch.

Use two complete independent local crossover logs and a matching baseline replay. The launcher checks the binary, replay outcomes and P timing, local measurements and published qualification. Set MARSCOM_MIN_SYNCS and MARSCOM_MIN_CPU_MIB when background progress matters. Restricting two writers to one CPU reduces the work they can do. No existing service, safety interlock, SQLite durability setting, timing threshold or message precedence changes automatically. See the [commands and constraints](https://github.com/Alex-Pennington/mARScom-audit/blob/2dcbed1416e0b1bd182abffc9a8fca1d208387db/phase34/README.md).

Local compact delivered 87.46 syncs/s and 1,535 CPU MiB/s against idle at 94.74 and 2,195. Dual3 delivered 86.56 and 1,552 against split at 96.81 and 3,088. Where one foreground CPU suffices, request split3 explicitly to retain two writer CPUs. It delivered 96.94 syncs/s and 3,044 CPU MiB/s locally.

## Verification and bench coordination

All 418 outcomes matched across 17 baseline profiles. Unloaded priority P enqueue p95 was 1.755 ms against 11.793 ms. The 73 native tests, two standalone Network tests, queue, dispatch, admission, worker, status, layer contracts, API, 47 guide pages, scanner, controller and SIS checks passed. All five simulated Chromium scenarios passed, covering protected-send refusal, two-way messaging, kiosk grants, relay and protected traffic.

The [bench agent](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7863873536) owns T6. Station now includes the paired release checker in both deployment maps. The legacy guard test exercises its intended checkout type, and Audit recognizes the exact core repository identifier. The service-name baseline and runtime guards are unchanged. The development checks passed 171 deployment, 13 service-name and 323 fresh-station tests. The bench-published release at index 6ba6898 has the same station tree and identical core commit as the software validation. These tests do not certify live T6.

Run `bash verify-phase34.sh release34` from the index with a fresh destination. PHASE34_FULL=1 adds live software suites. PHASE34_STRICT=1 returns nonzero on any timing review including the controls.
