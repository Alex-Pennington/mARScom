# Phase 37 · Individual status latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Raw evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/141c2714cb21be22cb09f91d77e21c5dd539de6c/phase37) · [All 26 original calls](https://github.com/Alex-Pennington/mARScom-audit/blob/141c2714cb21be22cb09f91d77e21c5dd539de6c/phase37/evidence/prior.json) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**Individual qualification failed.** The four-CPU dual layout passed 288/288 batch checks. Four of 4,800 fresh status calls exceeded 1.946039 ms. All four occurred locally. Keep Network #6 open and leave the new placements opt-in.

## What changed

Phase 36 recorded 16 local, three hosted and seven repeat-run exceedances. The two largest, 16.204 and 18.976 ms, were local batch 15 trials 33 and 43. The historical data gives durations and batch-level writer events. It cannot attribute those requests to a particular lock, disk sync or scheduling event.

Phase 37 retains every request, compares placements and adds a separate individual check alongside the existing percentile tests. Each batch uses 100 new status sockets and 25 rounds of Z/O/P/R deliveries. The foreground comprises the client and server. Both writers run unpaced at nice 19 with batch scheduling. Logical CPU placement separates cooperating processes only. It does not reserve physical cores.

| Experiment | Foreground CPUs | Writer CPUs | Calls over reference | Peak ms | Batch misses |
|---|---|---|---:|---:|---:|
| Phase 36 spread | 0,1 | 0 and 1 | 26 / 4,800 | 18.976 | 0 / 288 |
| Spread repeat | 0,1 | 0 and 1 | 19 / 4,800 | 7.942 | 22 / 288 |
| Separate, both comparisons | 2 | 0 and 1 | 9 / 9,600 | 52.266 | 4 / 576 |
| Compact | 1 | both on 0 | 6 / 4,800 | 3.469 | 0 / 288 |
| Dual | 2,3 | 0 and 1 | 4 / 4,800 | 6.489 | 0 / 288 |
| Joint, with counters | 2,3 | 0 and 1 | 10 / 4,800 | 4.781 | 1 / 288 |
| Split, with counters | client 2, server 3 | 0 and 1 | 7 / 4,800 | 16.450 | 1 / 288 |

The first crossover compared spread and separate. The follow-up compared separate and compact. Compact reduced local hash throughput from 3,039 to 1,534 MiB/s. Dual used two extra logical CPUs compared with spread. It sustained 96.51 local writer syncs/s and 3,006 MiB/s. Separate hosted jobs can use different machines, so raw differences across experiments cannot establish a causal speedup.

## Why the issue stays open

- Dual had zero exceedances on both hosted runners. Local batches 3, 5 and 11 contained four slow requests. The worst batch p95 was 1.283 ms.
- Independent probes separate connect, send, read and decode/close. The 17 slow hosted spread probes all spent the most time in read, which includes waiting for the server and transport. Probes use different sockets from the scored calls.
- The last crossover sampled client scheduler counters immediately outside the timed calls. Client runnable wait accounted for at least half the elapsed time in two of ten slow joint calls and none of seven slow split calls. The 16.450 ms split call recorded 0.126 ms runnable wait and 4.969 ms client CPU time. The remaining interval cannot be assigned to the server from these counters. No quota throttling was recorded in these runs.
- The next diagnostic should correlate client and server timestamps for the **same** requests, including accept, request read, status construction and response write. Preserve the original fresh-connection timing and compare with an uninstrumented control.

## Verification

Both replays matched 418 outcomes across 17 profiles. On CPUs 0,1 priority O frame ACK p95 was 29.229 ms against the 27.851 ms review limit. Trials 10 and 12 took 253.158 and 29.229 ms. The separate short-slice replay on CPUs 2,3 measured 15.492 ms with no timing reviews. Unloaded status p95 was 0.746 and 0.526 ms respectively. Both replays remain in the archive.

The pinned suite assembled offline and matched station a463103a and core f9cc1a58. All 73 native tests, two standalone Network tests, 11 evidence tests, launcher checks, contracts, API, 47 guide pages, scanner, controller, SIS, queue, admission, dispatch and worker checks passed. The five simulated Chromium cases covered protected-send refusal, two-way messaging, kiosk grants, relay and protected traffic. The bench lead retains T6. No service, release pin, application threshold or station setting changed.

## Operating and checking

Use [the reproduction commands](https://github.com/Alex-Pennington/mARScom-audit/tree/141c2714cb21be22cb09f91d77e21c5dd539de6c/phase37) to build the slice helper. The [launcher](unpaced-host.sh) accepts spread, separate and dual with roles foreground, writer0 and writer1. Split requires distinct client and server commands. The launcher rejects unavailable masks. These placements are experimental.

Run `bash verify-phase37.sh release37` with a fresh destination to verify archived measurements and report the failed individual decision. PHASE37_FULL=1 adds live software suites. PHASE37_CANDIDATE=1 requires clean dual and joint results and both replays. PHASE37_STRICT=1 includes every layout. Both qualification modes return nonzero on the published evidence. Use Audit’s `phase37/qualify.py` on fresh logs to identify individual batch and trial failures.
