# Phase 35 · Status latency on shared CPUs

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Raw data and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/fcfcc09a6a9d6acb1836094165cd71480e036d2a/phase35) · [Hosted tests](https://github.com/Alex-Pennington/mARScom/actions/runs/50473913779) · [Coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**All 48 paced batches passed the 1.946 ms status p95 limit.** Worst p95 was 1.111 ms. All 288 paced timing checks passed. Network #6 remains open for jobs that cannot cooperate. Strict qualification includes nine unpaced status misses.

## What changed

[Reconstruction](https://github.com/Alex-Pennington/mARScom-audit/blob/fcfcc09a6a9d6acb1836094165cd71480e036d2a/phase35/evidence/prior.json) identified the 17 Phase 34 misses. All 16 hosted idle batches exceeded the limit, with p95 between 1.966 and 2.078 ms. Local reserve batch 7 reached 3.377 ms. The earlier client traces explained only part of the delay.

We varied how long the background jobs ran between voluntary pauses. The [Apps helper](https://github.com/Alex-Pennington/mARScom-apps/blob/7708b2d004d5de7d58bd8008baddd45a70741e34/appliance/packaging/cooperative.py) checks elapsed time between short work units. After 350 µs it requests a 100 µs sleep. Each run alternated paced jobs with controls in eight balanced blocks. Both writers kept their original CPU assignments and scheduler policy. The same foreground binary handled all four conditions within each run. Every batch included 100 fresh status connections and 100 deliveries.

## Measured tradeoff

Each row compares eight unpaced batches with eight paced batches. Rates cover the active foreground interval. MiB/s measures hashing work. Each sync follows a 64 KiB write.

| Run and layout | Status misses before → paced | Worst p95 ms | Syncs/s | Hash MiB/s |
|---|---:|---:|---:|---:|
| Hosted idle | 6 → 0 | 2.229 → 1.111 | 97.41 → 97.39 | 2142 → 1382 |
| Repeat idle | 0 → 0 | 1.946 → 1.110 | 95.81 → 95.58 | 1591 → 1176 |
| Local idle | 0 → 0 | 0.889 → 0.493 | 92.92 → 91.69 | 2097 → 1369 |
| Hosted reserve | 0 → 0 | 0.713 → 0.754 | 86.30 → 96.71 | 1327 → 1113 |
| Repeat reserve | 0 → 0 | 1.075 → 0.637 | 83.95 → 94.59 | 1321 → 1131 |
| Local reserve | 3 → 0 | 3.868 → 0.732 | 74.75 → 93.58 | 1270 → 1027 |

Across 4,800 calls per condition, individual requests above the p95 reference fell from 151 to zero. All unpaced delivery checks also passed. No batch recorded quota throttling. The repeat idle control peaked at 1.945626 ms and passed before rounding. Pacing reduced background compute throughput by 14–36%. Hosted reserve already passed and its worst p95 increased slightly. The results support shorter background bursts as a mitigation. They cannot separate the effect of reduced compute load from more frequent opportunities to schedule the foreground.

Use the helper only for deferrable jobs with short units outside locks and transactions. Measure local throughput before adoption. For noncooperating work, use [disjoint placement](PHASE34.md) where available. No station defaults, release pins, API behavior, SQLite settings or thresholds changed. The bench agent owns T6.

## Verification

All 418 outcomes matched across 17 baseline profiles. Unloaded status p95 was 0.396 ms and priority P enqueue p95 was 2.431 ms. All 73 native tests, two standalone Network tests, the helper test and six evidence tests passed. Checks covered layer contracts, API, 47 guide pages, scanner, controller, SIS, admission, dispatch, queue and workers. Five simulated Chromium cases passed, covering missing-controller refusal, two-way messaging, kiosk grants, relay and protected traffic.

Run `bash verify-phase35.sh release35` with a fresh destination to verify recorded results and enforce the paced and replay gates. Set PHASE35_FULL=1 for the live software suites. PHASE35_STRICT=1 includes unpaced controls and returns nonzero for this evidence. The dedicated Phase 35 workflow collects fresh shared CPU comparisons separately.
