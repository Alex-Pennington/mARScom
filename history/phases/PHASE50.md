# Phase 50 · WAL latency on shared Munin

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Verified NVMe evidence](https://github.com/Alex-Pennington/mARScom-audit/blob/caab00449cc0f0bc18a73d84c265c6406d4c19a0/phase50/evidence/nvme.json) · [Verified SATA evidence](https://github.com/Alex-Pennington/mARScom-audit/blob/caab00449cc0f0bc18a73d84c265c6406d4c19a0/phase50/evidence/sata.json)

**Network #6 remains open.** Keep the station pair on NVMe. Switching the pair to SATA failed both passes and produced more delivery misses. The shared host was busier during the NVMe run, so this comparison cannot isolate the effect of the SSD alone. The application, thresholds and durability settings remain unchanged.

The strongest signal in the NVMe diagnostic was long WAL sync time with little runnable wait. The next measurement should trace block request issue and completion times for syncs and unrelated disk activity during a burst. Host-wide pressure alone cannot distinguish filesystem waits from drive service time.

All 16 file checksums matched. Both runs used the same binary. Linux reported zero instantaneous in-flight requests for every sample on both devices. **Mean depth is an estimate** from weighted I/O milliseconds divided by elapsed milliseconds. It reflects outstanding work over the observation window and does not measure instantaneous hardware queue depth. Sampling gaps reached 14.14 ms. Brief events can share the same samples.

## NVMe station pair, SATA competitors

[Bench return](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7887415419)

| Pass | Batch checks passed | Individual status passed | Missed delivery gates | Worst O inbox p95 ms | Worst O ACK p95 ms |
|---|---:|---:|---|---:|---:|
| 1 | 189/192 | 3,194/3,200 | Inbox twice, ACK once | 21.191 | 31.116 |
| 2 | 188/192 | 3,196/3,200 | All four in batch 6 | 135.069 | 157.952 |

The verifier reproduced exit 1. All status medians and p95s passed. Individual status peaked at 2.184 ms. The release admission recorded 4.414 busy cores out of eight. Neither window reported throttling. Pass 2 batch 6 saw the highest estimated mean NVMe depth of the 64 delivery windows, 1.707 against a median of 0.823. Host I/O pressure was 15.34%. Several passing batches had higher I/O pressure. This metric alone would be a poor admission rule.

In the separate trace, all four delivery misses came from split batch 28. The same-disk arm had none. **232 of 235** split WAL flushes of at least 20 ms occurred in that one batch. This concentration limits what the arm totals can tell us about placement. All four missed ranks had complete marker sequences. Elsewhere 24 messages lacked an ACK marker and three lacked an enqueue marker. The verifier retained all observations and recorded the gaps.

| Split WAL call duration | Calls | Median sync ms | Median runnable wait ms | Median prior NVMe depth estimate | Median prior I/O pressure |
|---|---:|---:|---:|---:|---:|
| Under 5 ms | 22,008 | 1.622 | 0.004 | 1.22 | 11.31% |
| 5 to under 20 ms | 343 | 10.202 | 0.010 | 1.22 | 16.98% |
| At least 20 ms | 235 | 31.623 | 0.019 | 1.94 | 19.52% |

The missed ACK rank spent 150.12 of 151.50 ms in overlapping WAL intervals counted once. The largest thread runnable wait around a contributing sync was 0.70 ms. The missed enqueue rank alone spent 46.79 ms in WAL sync against a 9.309 ms total limit. Reducing polling or wake time alone cannot bring this case within budget.

![WAL duration and runnable waits compared with weighted depth and pressure in diagnostic batch 28](https://raw.githubusercontent.com/Alex-Pennington/mARScom-audit/caab00449cc0f0bc18a73d84c265c6406d4c19a0/phase50/evidence/burst.png)

## Reversed placement with the pair on SATA

[Tyr-lead’s second run](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7887678470) used the same launcher and limits. The SATA drive also hosts the operating system. The release admission recorded 1.452 busy cores. Neither window reported throttling.

| Pass | Batch checks passed | Individual status passed | Worst O inbox p95 ms | Worst O ACK p95 ms |
|---|---:|---:|---:|---:|
| 1 | 185/192 | 3,200/3,200 | 345.203 | 518.775 |
| 2 | 182/192 | 3,198/3,200 | 371.752 | 536.429 |

All four delivery gates failed together in three batches. Those were the three highest estimated SATA depth windows. In the separate diagnostic there were seven misses with writers on SATA and nine with writers on NVMe. All 16 missed ranks had complete markers. Another 22 sequences lacked a marker. With writers on NVMe the SATA pair had 241 WAL calls of at least 20 ms, with a median duration of 66.59 ms. The median measured runnable wait around these calls was zero.

## What the measurements cover

Tyr-lead ran [the pinned launcher](https://github.com/Alex-Pennington/mARScom/blob/708f15266c6fda64479ae9522b6efd7c9b2d91ee/confirm50.sh) on shared Munin. SQLite databases and WALs stayed on NVMe in the first run. Two unpaced competitors on CPUs 0–1 used SATA during the first qualification. Only the two disk roles switched in the second run. The foreground used CPUs 2–3. A separate CPU 4 process sampled both whole disks and host pressure, buffering the data in memory. No isolation, host reconfiguration or changes to SQLite durability, release code or [limits](CONFIRM46.md#batch-limits-and-misses) were part of this run.

Each pair of release passes ran without syscall tracing. Each batch has separate status and delivery windows. Host counters can identify a busy interval but cannot identify a specific release transaction. A separate diagnostic compared 32 pairs with the competing writers on NVMe or SATA. Only this diagnostic recorded individual SQLite sync calls and thread waits.

[Counter definitions and replication](https://github.com/Alex-Pennington/mARScom-audit/tree/caab00449cc0f0bc18a73d84c265c6406d4c19a0/phase50) explain how the nearest enclosing samples are joined to each sync. Linux in-flight requests approximate queue depth. Host pressure describes all processes. A longer call has more chances to coincide with a peak, so the analysis also examines the preceding 10 ms. Scheduler waits can overlap sync time and must not be added to it.

## Local regression checks

[Replay and browser evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/caab00449cc0f0bc18a73d84c265c6406d4c19a0/phase50/evidence) records 418 matching outcomes in 17 profiles with **two timing reviews**. Priority O inbox p95 was 33.818 ms against 20.820 ms and frame ACK p95 was 40.988 ms against 27.851 ms. Replay trials 6 and 10 were slow by inbox observation. Trial 14 reached the inbox in 6.034 ms and ACK in 40.988 ms. This local replay had no device telemetry.

Native layer, API, 47 guide pages, station, scanner, SIS and three Network tests passed. The five simulated browser cases passed, covering controller refusal, protected traffic, round trip, kiosk authorization and relay. All 18 counter, placement, trace and confirmation tests passed. The previous Munin export reproduced byte for byte. A single-filesystem smoke test covered 200 deliveries. Synthetic counters exercised the verifier separately from the measured host evidence.
