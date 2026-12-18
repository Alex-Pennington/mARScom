# Phase 15 · Network #6 timing

[Dedicated run](https://github.com/Alex-Pennington/mARScom/actions/runs/50363604175) · [Measurements and method](https://github.com/Alex-Pennington/mARScom-audit/tree/19410fc8124589713e7b5d52645d114204e6a607/phase15) · [Verification](verify-phase15.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

## Decision

All 18 candidate checks passed on a dedicated GitHub-hosted Ubuntu VM. Both releases used the same two CPUs, fresh databases and the original polling intervals. Each release ran six batches of 100 messages. Each O p95 uses 25 samples from one batch.

| ACP127-O p95 in ms | Previous median | Revised median | Worst revised | Limit |
| --- | ---: | ---: | ---: | ---: |
| Enqueue | 1.93 | 1.37 | 1.65 | 9.31 |
| Inbox | 5.23 | 5.07 | 5.22 | 20.82 |
| Frame ACK | 6.64 | 5.80 | 5.88 | 27.85 |

The prior release also passed in isolation. The observed change reduced overhead. It does not guarantee these latencies on a saturated host. With simultaneous compilation and browser tests both versions breached the limits on this workspace. The [audit](https://github.com/Alex-Pennington/mARScom-audit/tree/19410fc8124589713e7b5d52645d114204e6a607/phase15) preserves the concurrent series separately.

## Changes

* [Apps](https://github.com/Alex-Pennington/mARScom-apps/commit/41642e7d1a2769dc9cb0072769a7b22eccdfe3bb) reserves the channel and station serials for `send_acp127` together after validation. A failure on the second reservation rolls back the first. The independent wrap limits are still 999 and 9999. Queue admission remains a separate durable operation.
* [Network](https://github.com/Alex-Pennington/mARScom-network/commit/4901a1cd1a55464586114c983cf47ca3c8be5522) batches instant-loopback send completion and ACK state changes with their respective event writes. An early ACK records the completed send in the same transaction. External log callbacks run after commit. The modem handoff stays outside transactions.
* SQLite WAL and FULL synchronous durability remain enabled. A separate diagnostic counted 4,548 disk syncs before and 3,668 after over 300 messages per build, a 19.3% reduction.

## Reproduction

Run `bash verify-phase15.sh /path/to/new-directory` to reconstruct the pinned release, check contracts and verify the saved evidence. Set `PHASE15_FULL=1` to rebuild the stack and repeat the broader audit. Use [Phase 15 isolated loopback](https://github.com/Alex-Pennington/mARScom/actions/workflows/loopback.yml) to repeat the controlled comparison. Its assembly script pins the measurement code used by the job. The release verifier then pins the audit revision containing the results.

The [bench work order](https://github.com/Alex-Pennington/mARScom-station/issues/34) remains separate. This release uses software simulations only.

## Verification

A clean assembly checked 725 historical observations, 117 profiles, 11 modem and link binary hashes, layer dependencies, API, 47 guide pages, station controller, scanner and SIS. The published revisions reproduced the tested sources. The serial rollback and wraparound regression passed within the 73 native tests. All four queue cases passed, and the application workflow output matched its reference.

All five simulated browser cases passed, covering refusal without a controller, two-way delivery, EMCON revocation, three-station relay and protected traffic. No hardware was used.

The additional shared-host replay still flagged all three ACP127-O p95 values after the simulator stopped. Enqueue measured 12.34 ms, inbox 34.23 ms and frame ACK 47.09 ms. The previous shared replay measured 15.96, 41.26 and 46.56 ms respectively. Treat the dedicated result as the controlled release check. Shared-host latency remains an operational concern.

All 418 replay outcomes matched the Phase 1 baseline across 17 profiles. No hard limit failed. The three timing reviews are preserved in the audit results.
