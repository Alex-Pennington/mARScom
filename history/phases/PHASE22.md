# Phase 22 · ACK scheduling and status under writer load

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Hosted run](https://github.com/Alex-Pennington/mARScom/actions/runs/50396176669) · [Measurements and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/5e182078b7a8fb0dee5abf188659deaa3ccde774/phase22) · [Station handoff](../../STATIONS.md)

Start with the [station pins](../../station-pins.txt), then advance [Apps to fe2d33c](https://github.com/Alex-Pennington/mARScom-apps/commit/fe2d33ce420f89723d2ac628eb5af1dde54e0385). Network delivery logic and SQLite durability are unchanged. Diagnostic hooks run only in a relinked Audit executable.

## Status

An idle API worker now accepts and serves a socket directly. A separate thread handles overflow only while all eight workers are busy. The FIFO still holds up to 16 additional sockets. Shutdown interrupts active I/O and joins threads before closing the listener. Each socket retains its own authorization context.

For repeated local sampling use `appliance-cli status --count 10`. Each reply is computed afresh. The CLI accepts 1–1000 samples and stops on an error, truncated reply or disconnect. It never retries a mutating command. This occupies one worker until the batch ends.

The table gives the median of six fresh-connection batch p95 values in milliseconds. Each batch has 100 requests. The p95 limit remains 1.946 ms.

| Writer workload | Phase 21 | Phase 22 | Passes before → after |
| --- | ---: | ---: | ---: |
| Concurrent build and browser simulation | 4.972 | 5.020 | 0 → 0 |
| Local after other jobs | 0.750 | 0.735 | 4 → 5 |
| GitHub hosted | 0.724 | 0.494 | 6 → 6 |

The hosted worst p95 improved from 1.296 to 0.895 ms. The local worst rose from 2.717 to 3.466 ms after competing jobs and from 9.871 to 12.901 ms under simultaneous work. Scheduler delays can affect both the client and the server. The comparisons do not isolate a single cause. Connection reuse has its own diagnostic comparison and does not replace the fresh-connection gate.

## Delivery and ACK traces

All 36 release delivery checks passed under writer load. These use the second slowest of 25 ACP127-O deliveries per batch. The replay matched 418 outcomes across 17 profiles with no timing reviews. Replay p95 was 0.628 ms for status, 3.338 ms for enqueue, 11.087 ms for inbox and 13.093 ms for ACK on O traffic.

| Worst batch p95 in ms | Phase 21 local | Phase 22 local | Phase 21 hosted | Phase 22 hosted |
| --- | ---: | ---: | ---: | ---: |
| Enqueue | 7.048 | 6.251 | 2.202 | 2.092 |
| Inbox | 15.486 | 14.400 | 6.097 | 5.917 |
| Frame ACK | 19.277 | 19.488 | 10.023 | 9.833 |

The separate diagnostic build correlated 600 synthetic deliveries per condition. The table shows interval p95 in ms across all four precedences. Selection to sender lookup includes submission. The sender can progress before the receiver returns, so the intervals overlap.

| Interval | Writer | Writer during other jobs |
| --- | ---: | ---: |
| Inbound commit to ACK queued | 0.135 | 2.955 |
| Queued to selected | 2.266 | 3.967 |
| Selected to modem submission return | 0.752 | 1.001 |
| Selected to sender ACK lookup | 3.230 | 8.679 |
| Sender lookup to committed ACK | 2.343 | 6.974 |
| Committed to client observation | 5.764 | 13.358 |
| Original TX callback entry to locked frame copy | 0.008 | 0.013 |

With only the writer, batch 1 P trial 15 took 74.391 ms end to end, including 22.429 ms waiting for selection. Under concurrent work, batch 1 R trial 23 took 198.128 ms, including 115.089 ms from selection to sender lookup. Its TX callback reached the locked frame copy in 0.038 ms. The observations point to multiple delays. The last interval before client observation can include waiting for the inbox poll. The measurements cannot distinguish thread scheduling from transport delays within the selection-to-lookup interval.

## Qualification

The separate writer-only connection experiment passed all four reused-socket status batches, with worst p95 0.522 ms versus 2.383 ms on fresh sockets. During competing work both methods missed all four writer batches. This experiment measures the protocol using the same Python client on each side. The CLI passed functional checks with 1, 100 and 1000 responses.

**Strict qualification failed.** Seven fresh-status p95 reviews remain across the release comparisons. Diagnostic samples are reported separately. Keep Network #6 open. Next, timestamp the modem handoff and the sender thread wakeup inside the longest interval. Compare CPU reservations for busy deployments before recommending a scheduling policy.

Contracts passed for layers, API, 47 guide pages, controller, scanner and SIS. All 73 native tests, four queue cases, dispatch rollback, worker lifecycle, parallel reads, CLI tests and five simulated browser cases passed. No physical station tests were performed.

Use `bash verify-phase22.sh release22` in a fresh workspace. The default checks archived outcomes and measurements. `PHASE22_STRICT=1` rejects recorded reviews. `PHASE22_FULL=1` also builds and runs the live software suite.
