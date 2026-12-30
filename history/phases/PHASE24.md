# Phase 24 · Status and ACK observation under load

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/17037595a6afdf7caf2a55b006622a150d420295/phase24) · [Hosted experiment](https://github.com/Alex-Pennington/mARScom/actions/runs/50402803041) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

## Changes

Build [Network c97c77b](https://github.com/Alex-Pennington/mARScom-network/commit/c97c77b852e11cfbb39d82a75c47ac50abf065af) and [Apps 1369ff2](https://github.com/Alex-Pennington/mARScom-apps/commit/1369ff22d60240e71734a3c610c48497d7dcfe98) together. Both copies of the store now prepare three count queries once per connection. Each call reads current rows and resets all cursors on exit. A second SQLite connection verified visibility across state changes and reopen. SQLite durability, API behavior, worker count, ACK policy, poll cadence and timing limits remain unchanged.

Median thread CPU time per count read fell from 26.38 to 4.72 µs on an empty store and from 57.77 to 30.94 µs with 100 queued messages. Each median uses four runs of 5,000 reads per build. The full status request includes other work and scheduling.

Use separate CPUs for competing jobs when available. On Linux, [the optional batch setting](https://github.com/Alex-Pennington/mARScom-apps/blob/1369ff22d60240e71734a3c610c48497d7dcfe98/appliance/README.md#linux-cpu-placement-for-a-busy-host) lets cooperating background jobs share application CPUs at reduced priority. This can slow those jobs. It only applies to a newly launched background command and descendants. Keep radio and safety services at their normal priority.

## Release measurements

Each host ran all six orderings of three conditions. The core and client used CPUs 0 and 1. Two durable writers used those same CPUs under ordinary or batch scheduling, or moved to CPUs 2 and 3. Each status batch used 100 fresh TCP connections with a 1.946 ms p95 limit. Delivery covers enqueue, inbox and frame ACK p95 for 25 ACP127-O messages per batch. Each writer advanced during every measurement window.

| Host and writer policy | Status p95 passes | Median batch p95 (ms) | Worst p95 (ms) | Delivery passes |
| --- | ---: | ---: | ---: | ---: |
| Local shared | 3/6 | 1.726 | 3.337 | 17/18 |
| Local split | 6/6 | 0.565 | 0.926 | 15/18 |
| Local batch | 5/6 | 0.734 | 2.095 | 18/18 |
| Hosted shared | 1/6 | 2.723 | 3.061 | 5/18 |
| Hosted split | 6/6 | 0.337 | 0.517 | 11/18 |
| Hosted batch | 6/6 | 1.066 | 1.885 | 13/18 |

The earlier local executable passed 1/6 shared and 6/6 split fresh-status batches during the Phase 24 control run. Host load varied across time windows. The within-build comparison is the stronger evidence for scheduling effects.

## From durable ACK to client observation

A separate diagnostic build traced every receiver and sender poll for 100 messages per batch. The same monotonic clock covers the ACK transaction return, worker entry, complete request, handler return and decoded client reply. The client checks the receiver before polling the sender. Published per-poll records omit message IDs, ports and payloads.

| Host and writer policy | Commit to observation p95 (ms) | Worst (ms) | Largest part of that worst observation |
| --- | ---: | ---: | --- |
| Local shared | 8.124 | 31.380 | read 16.964 ms |
| Local split | 3.501 | 15.457 | receiver 10.369 ms |
| Local batch | 5.153 | 14.383 | receiver 9.193 ms |
| Hosted shared | 5.987 | 127.666 | receiver 126.368 ms |
| Hosted split | 2.953 | 102.182 | receiver 101.154 ms |
| Hosted batch | 5.339 | 175.493 | handler 174.853 ms |

On the hosted split run, batch 4, ACP127-P trial 9, the sender committed at 3.132 ms. The receiver poll returned at 104.286 ms. Only 1.028 ms remained until the client saw the ACK. On the hosted batch run, batch 3, ACP127-Z trial 4, the final sender handler itself took 174.853 ms with 0.239 ms of worker runnable wait around that request. These are different delay sources. The next investigation should time the store lock, message view and inbox extras inside both handlers on the same poll. The available clocks cannot distinguish blocked I/O from lock waits there.

The probe changes timing and has separate binaries. Scheduler counters overlap the measured spans. The response interval includes diagnostic logging. Release decisions use uninstrumented binaries exclusively.

## Verification

Run `bash verify-phase24.sh release24` with a new destination. Set `PHASE24_STRICT=1` to reject timing reviews. Set `PHASE24_FULL=1` to rebuild and run the live software suites. The [observation workflow](../../.github/workflows/observation.yml) reproduces the hosted comparison. The bench lead retains responsibility for station verification through issue #1.

All 418 baseline outcomes matched across 17 profiles. No baseline timing review was triggered. Fresh status p95 was 0.795 ms. The layer, API, 47-page guide, controller, scanner and SIS contracts passed. Both standalone network tests, all 73 native tests, queue, dispatch rollback, concurrent reader, worker, placement and status CLI checks passed. The five simulated browser scenarios covered refusal, bidirectional exchange, kiosk authorization, relay and protected traffic.

**Strict qualification failed. Keep Network #6 open.** Across both hosts, split placement passed 12/12 fresh-status p95 checks. Batch scheduling passed 11/12 with one local miss at 2.095 ms. Ordinary shared scheduling passed 4/12. The 16 strict reviews comprise that one batch status miss and 15 delivery misses across split and batch. The untreated control is reported separately. Phase 23 scored only split placement and baseline replay, so its aggregate review count covers fewer checks. No CPU quota throttles were recorded during the measured comparisons.
