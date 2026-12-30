# Phase 47 · Gangleri delivery and status latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Original handoff](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7884834128) · [Per-batch reconstruction](https://github.com/Alex-Pennington/mARScom-audit/blob/5e0c343a165481287d0f1066ce9294dcb17734d1/phase47/windows.json) · [Second window](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7885192334)

**Network #6 remains open.** The two Gangleri passes on the live development station missed 26 delivery gates in 12 batches and 18 individual status calls in 16 batches. Only two batches had both kinds of miss. All status medians and p95s passed. The original [limits](CONFIRM46.md#batch-limits-and-misses) still apply.

## Gangleri service isolation

[Authorization and scope](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7885984668) · [Tyr-lead’s report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7886170276) · [Verified results](https://github.com/Alex-Pennington/mARScom-audit/blob/24f6aaeb0e3fea9b9da6d5416e5f350084a866ff/phase47/isolated.json) · [Reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/24f6aaeb0e3fea9b9da6d5416e5f350084a866ff/phase47#gangleri-service-isolation)

**All 6,400 individual status calls passed. Both release passes failed on delivery.** On 2026-12-20 Tyr-lead ran [the original two-pass launcher](https://github.com/Alex-Pennington/mARScom/blob/b885a39b256bd02fa1b244d0b305fadfa9f852a3/confirm46.sh) with default writer I/O priority, the same NVMe volume and executable digest, and unchanged limits. We verified the two file hashes, reconstructed every gate and reproduced exit 1. The executable digest is from the station report and matches all 64 records.

| Pass | Batch checks passed | Status calls passed | Peak status ms | Worst O inbox p95 ms | Worst O ACK p95 ms |
|---|---:|---:|---:|---:|---:|
| 1 | 188/192 | 3,200/3,200 | 0.390807 | 99.750 | 143.331 |
| 2 | 184/192 | 3,200/3,200 | 0.296360 | 64.109 | 68.054 |

Against the preceding shared-service qualification, individual status misses fell from 20 to zero and batch misses from 22 to 12. All four delivery gates failed together in pass 1 batch 19 and pass 2 batches 15 and 24. Those gates cover O and P enqueue, O inbox and O frame ACK. Both status batch metrics passed throughout.

The three affected windows contained competing write and sync peaks of 52.877, 60.054 and 42.065 ms respectively. A passing window reached 772.799 ms. Window peaks alone cannot identify a storage cause. The next useful measurement is per-message WAL sync and scheduler timing in the same isolated layout.

**Service placement restored at 11:49:47 UTC.** The initial isolation snapshot and all 11 periodic checks showed the three service groups on CPUs 4–5. The launcher pinned writers to 0–1 and foreground work to 2–3. Kernel threads and interrupts remained eligible on all CPUs. The ten service main PIDs were active throughout sampling with unchanged restart counts. The original and final placement snapshots matched, including restored 0–5 affinity and unset group limits. Tyr-lead confirmed removal of the safety timer and no persistent changes.

## Longer comparison on Gangleri

[Run report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7885593217) · [Verified comparison](https://github.com/Alex-Pennington/mARScom-audit/blob/d712f615e5f59f3653150866abad3229f9bd6a57/phase47/gangleri-paired.json) · [Individual misses](https://github.com/Alex-Pennington/mARScom-audit/blob/d712f615e5f59f3653150866abad3229f9bd6a57/phase47/gangleri-extended.json) · [Development VM](https://github.com/Alex-Pennington/mARScom-audit/blob/41433ceafe37c12aa5cf15964eb1c1c4c6672875/phase47/evidence/paired.json)

We verified both handoff SHA-256 hashes, checked every batch against the previous executable digest and regenerated all scores from raw samples. The [diagnostic](diagnose47.sh) alternated the writer I/O class for 32 pairs. Both clients ran equally often. Exit 0 indicates successful data collection. **Neither setting met all limits.**

| Host and writer I/O | Batch misses / 192 | Individual status misses / 3,200 | Writer syncs/s | Hashes/s |
|---|---:|---:|---:|---:|
| Gangleri default | 17 | 4 | 88.91 | 13,385 |
| Gangleri idle | 2 | 3 | 90.17 | 13,437 |
| VM default | 3 | 19 | 94.36 | 42,068 |
| VM idle | 0 | 16 | 94.56 | 42,170 |

On Gangleri, delivery missed in eight default batches and two idle batches. With idle I/O the remaining misses were O frame ACK p95 **33.94 ms** and O inbox p95 **20.99 ms**. No individual call was omitted. Status spike counts favored idle in four pairs and default in three, with 25 ties. The comparison supports further testing of idle I/O for competing jobs only. The device scheduler was `none`, so the run does not establish a mechanism.

Five of seven Gangleri status spikes had at least 1 ms of scheduler wait around the client call. The counters include their own overhead. The other two spikes occurred on calls 1 and 3 with little client wait. The largest, 10.182 ms, needs server-side timing to distinguish socket, handler and server scheduling delay. The measured policy changes remain experimental. Both original release passes below still count.

## Gangleri follow-up

[Station report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7885361699) · [Verified measurements summary](https://github.com/Alex-Pennington/mARScom-audit/blob/1c2033496f45bc44e55d63b9bdf4636c53836c15/phase47/gangleri-summary.json) · [Verification procedure](https://github.com/Alex-Pennington/mARScom-audit/tree/1c2033496f45bc44e55d63b9bdf4636c53836c15/phase47#gangleri-follow-up)

Both passes failed. The same reported binary digest appears throughout both sessions. We checked all 64 new records, recalculated the release gates, matched the launcher decisions and exit 1, then reconstructed the independent 16-batch pilot. The station executable itself was unavailable for independent hashing. The new launcher ran without a delegated scope or permission workaround. Admission saw 2.574 and 2.702 busy cores out of six for release and pilot respectively. Live station services continued running.

| Pass | O enqueue misses | O inbox misses | O ACK misses | P enqueue misses | Individual status misses | Peak status ms |
|---|---:|---:|---:|---:|---:|---:|
| 1 | 2 | 5 | 4 | 2 | 13/3,200 | 7.697 |
| 2 | 2 | 5 | 1 | 1 | 7/3,200 | 3.420 |

All status median and p95 batches passed. Each client saw ten individual spikes. Compared with the first Gangleri run, batch misses fell from 26 to 22 and individual misses rose from 18 to 20. Worst O inbox p95 reached 208.798 ms and O ACK p95 reached 448.550 ms. The changes to setup and visibility did not resolve latency.

| Gangleri pilot | Batch misses / 48 | Individual misses / 800 | Writer syncs/s | Hashes/s |
|---|---:|---:|---:|---:|
| Default | 5 | 1 | 85.10 | 12,649 |
| Idle I/O | 0 | 2 | 91.96 | 13,850 |

Four default misses occurred in a single batch, including a 325.237 ms ACK p95 overlapping a 40.939 ms competing write and sync. None of the three status spikes coincided with a logged write. The NVMe device used the **none** scheduler. A longer controlled comparison with per-call scheduler timing is needed before attributing delivery changes to I/O priority. Both pilot arms failed the individual gate.

## What the original measurements establish

| Window | Batches with misses | Median peak competing write and sync in affected batches | Median peak in unaffected batches |
|---|---:|---:|---:|
| Delivery | 12 of 64 | 11.426 ms | 8.211 ms |
| Status | 16 of 64 | 2.875 ms | 3.308 ms |

Four delivery windows with misses contained a writer operation taking at least 20 ms, compared with one of the 52 passing windows. Eight affected windows had no such completed operation. The control and direct clients saw 10 and 8 status spikes respectively. Neither switching clients nor explaining all failures by slow writes fits these observations.

Each peak covers a competing writer's pwrite and fdatasync, including any time descheduled. It does not measure the station WAL. The original records give completion times within broad windows, including fixture teardown in the delivery window. They cannot attribute an individual miss to a specific write. The two clients used the same 100 µs slice and unpaced writers. No threshold, API, SQLite durability setting or station service was changed.

## Host fixes and separate experiment

The [launcher](confirm46.sh) now creates private fixtures even under umask 002. On a physical cgroup v2 root without cpu.max, admission reads root CPU use and checks quotas down the calling process's hierarchy. The old delegated scope excluded other station services from the busy-core estimate. A missing throttle counter is explicitly marked. One second of admission sampling cannot guarantee isolation throughout a run.

Run `bash confirm47.sh /fresh/path/on/durable-storage` from the index checkout with the [Phase 46 prerequisites](CONFIRM46.md#reproduce-on-a-software-only-host) and Linux ionice. This builds the same Apps and Network revisions and runs both uninstrumented release passes first. A completed release writes measurements.jsonl, decisions.txt, binary.sha256 and qualification.exit. Exit 0 indicates release success and a completed pilot, 1 preserves a release failure, and 2 signals an incomplete run or pilot. Inspect the files and setup log for early errors.

The separate pilot compares eight matched pairs in both orders. It retains monotonic client endpoints for status, enqueue, inbox and ACK. The only treatment is idle I/O priority for both competing writers. CPU masks, hash loop, write size, sync, client rotation and application sources stay fixed. The release verifier rejects instrumented or I/O-treated batches. See pilot.json and pilot.jsonl for diagnostics.

## Development VM

[Raw samples and replay](https://github.com/Alex-Pennington/mARScom-audit/tree/f0c1c13cb45235c86f6b8c6bd6a85f25353e2d31/phase47/evidence) · [Independent scorer](https://github.com/Alex-Pennington/mARScom-audit/blob/f0c1c13cb45235c86f6b8c6bd6a85f25353e2d31/phase47/handoff.py)

The two uninstrumented passes on the shared VM failed. Pass 1 missed 8/192 batch checks and 22/3,200 status calls. Pass 2 missed 13/192 and 29/3,200. Foreground CPU steal measured 4.520% and 6.586%. These are VM results only. The independent scorer matched the release decisions and returned exit 1.

The diagnostic ran before the release pair locally. Gangleri uses the opposite order.

| Writer I/O priority | Batch misses / 48 | Status spikes / 800 | Writer syncs/s | Hashes/s |
|---|---:|---:|---:|---:|
| Default | 5 | 16 | 91.28 | 37,407 |
| Idle | 4 | 4 | 92.67 | 38,723 |

The VM reported the block scheduler as `none`. The writer processes accepted idle priority, but the device may ignore it. Across both arms, all nine failing delivery ranks overlapped a recorded writer operation. Twelve of 20 status spikes had no recorded overlap. Longer calls have more opportunity to overlap. The small pilot cannot establish causation or justify adopting idle I/O priority as a fix.

## Regression checks

The baseline replay matched 418 outcomes across 17 profiles with no timing reviews. The layer, API, guide (47 pages), station, scanner and SIS checks passed, as did all three Network tests. Simulated browser coverage passed all five cases covering refusal without a controller, protected traffic, round trip, kiosk authorization and relay.
