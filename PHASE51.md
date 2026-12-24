# Phase 51 · WAL allocation and status latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) was [closed on 2026-12-20](https://github.com/Alex-Pennington/mARScom-network/issues/6#issuecomment-7896242403) on its original ACP127-O inbox criterion, using this phase's 128 inbox checks. The broader release qualifications below still fail. [Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/2cdc1397ca95ef3921ff723847f00156e42f16c9/phase51) · [Previous storage study](PHASE50.md)

**Latency track stopped (Alex, 2026-12-22).** The timing "failures" in Phases 33–51 are review flags, not faults. [Phase 10](https://github.com/Alex-Pennington/mARScom-audit/blob/2cdc1397ca95ef3921ff723847f00156e42f16c9/phase10/audit.py#L87) set each review limit at baseline × 1.25 + 1 ms on 25- or 100-trial loopback samples, and kept a separate hard limit from the Phase 1 baseline ([limits](https://github.com/Alex-Pennington/mARScom-audit/blob/2cdc1397ca95ef3921ff723847f00156e42f16c9/phase10/report/measurements.csv)). No hard limit was ever breached, and every functional check passed. Status calls have no hard limit at all. The per-call status check that Phase 37 added compares single calls against a p95-derived review limit, so occasional exceedances are expected. Reopen this track only if a hard limit fails.

**Keep the production store and durability settings unchanged.** The Priority O inbox passed all 128 loaded batch checks here. With default writer I/O every delivery check passed, yet individual status latency exceeded 1.946039 ms 36 times. The idle writer policy also failed qualification. One shared virtual disk cannot qualify the independent NVMe/SATA placement.

## Uninstrumented release

Each session used the Phase 50 release binary, two consecutive 32-batch passes, 100 fresh status sockets and 100 deliveries per batch. Two unpaced batch writers at nice 19 ran on CPUs 0 and 1. The foreground ran on CPUs 2 and 3. All 12,800 status calls and 12,800 deliveries are included. No CPU quota throttles occurred. The idle I/O session ran first. These sessions were separate windows, so differences across them cannot establish a policy effect.

| Writer I/O | Pass | Batch checks passed | Status calls over limit | Peak status ms | Worst O inbox p95 ms | Worst O ACK p95 ms |
|---|---:|---:|---:|---:|---:|---:|
| Default | 1 | 192/192 | 9 | 8.273 | 18.837 | 22.365 |
| Default | 2 | 191/192 | 27 | 41.298 | 17.727 | 24.780 |
| Idle | 1 | 191/192 | 9 | 4.147 | 19.926 | 29.355 |
| Idle | 2 | 192/192 | 9 | 25.870 | 17.687 | 21.646 |

Default pass 2 batch 13 had six slow calls and status p95 of 2.167 ms. Idle pass 1 missed the 27.851 ms ACK limit once. No release request was instrumented. The separate diagnostics cannot identify which device operation or scheduling event caused those specific misses.

## WAL reservation experiment

Before the first WAL sync the diagnostic reserved 4 MiB per station without changing file length. Every sync still ran. Each series contains eight adjacent pairs balanced by client and treatment order. The table shows pooled p95 in ms for syncs where WAL length increased, and the number of pairs where reservation lowered that batch’s growth p95.

| Series | Control | Reserved | Pairs improved | Median paired change ms |
|---|---:|---:|---:|---:|
| Idle I/O | 1.984 | 1.083 | 7/8 | −0.561 |
| Idle repeat | 1.898 | 1.893 | 5/8 | −0.276 |
| Default | 1.669 | 1.414 | 6/8 | −0.352 |

All 4,800 diagnostic deliveries had complete commit markers. Neither arm missed a delivery gate. Reservation improved growth p95 in 18 of 24 pairs, but the pooled improvement nearly disappeared on repeat. With default priority the reserved sender had a 25.976 ms ACK sync with 0.037 ms runnable wait. Six writes and two flushes completed on the virtual disk in the surrounding interval. Those counters include other processes. They cannot identify the specific request that blocked SQLite. All three control syncs above 20 ms came from one idle batch.

The Linux VM exposes one virtual disk and no kernel tracing interface. The optional block request reader passed synthetic tests only. Separating filesystem waits from device activity on physical storage remains unverified. The experiment ran entirely on disposable local fixtures, without station activity or external jobs. The initial diagnostic stopped before its first batch because the child environment omitted the device counter path. The launcher now passes both probe settings to the synthetic child. No release batch was repeated.

## Next measurement

Of 16 slow diagnostic status calls, eight recorded client CPU time above half their elapsed time and four recorded runnable wait above half. The counters bracket the observation and can include measurement overhead. Instrument socket setup, serialization, reads and parsing in the direct and control clients against a fixed local reply and the real host. Keep the release client and limits unchanged. Measure device request overlap separately when a monotonic kernel trace is available.

## Regression checks

All 418 baseline outcomes matched in 17 profiles. Priority P inbox and ACK p95 required review at 75.319 and 90.228 ms against 55.022 and 62.436 ms. Priority O inbox p95 was 9.195 ms. The native layer, API, 47 guide pages, controller, scanner, SIS and three Network tests passed. All five simulated browser cases passed. The 31 existing audit tests and five new reader tests passed. The process-exit recovery check preserved the committed insert, discarded the uncommitted one and passed SQLite integrity checks in both arms.
