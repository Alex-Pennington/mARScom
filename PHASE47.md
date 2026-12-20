# Phase 47 · Gangleri delivery and status latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Original handoff](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7884834128) · [Per-batch reconstruction](https://github.com/Alex-Pennington/mARScom-audit/blob/5e0c343a165481287d0f1066ce9294dcb17734d1/phase47/windows.json) · [Second window](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7885192334)

**Network #6 remains open.** The two Gangleri passes on the live development station missed 26 delivery gates in 12 batches and 18 individual status calls in 16 batches. Only two batches had both kinds of miss. All status medians and p95s passed. The original [limits](CONFIRM46.md#batch-limits-and-misses) still apply.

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
