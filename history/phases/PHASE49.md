# Phase 49 · Independent writer storage

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Gangleri inventory](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7886729659) · [Munin inventory](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7886819376) · [Bench start](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7886896519) · [Launcher](confirm49.sh)

**Network #6 remains open.** Independent storage reduced typical delivery times on shared Munin. It did not meet the two-pass requirement. Keep it optional and retain the existing durability settings and latency limits.

[Bench return](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7887074158) · [Verified measurements](https://github.com/Alex-Pennington/mARScom-audit/blob/1a6cc242c113fb414f8f635585466da6d2a24c24/phase49/evidence/munin.json) · [Recovery procedure](https://github.com/Alex-Pennington/mARScom-audit/tree/1a6cc242c113fb414f8f635585466da6d2a24c24/phase49#munin-partial-diagnostic)

## Separate-device qualification

| Pass | Batch checks passed | Status calls passed | Peak status ms | Worst O enqueue p95 ms | O inbox | O ACK | P enqueue |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | 192/192 | 3,200/3,200 | 1.260 | 5.215 | 14.114 | 16.780 | 4.159 |
| 2 | 188/192 | 3,200/3,200 | 1.201 | 47.571 | 121.793 | 157.489 | 41.037 |

All four misses came from pass 2, batch 17. The longest recorded competing write and sync in that batch took 5.027 ms on SATA. Both admission windows recorded zero throttles. The uninstrumented release data cannot tell us which NVMe operation or host activity caused that burst. The next useful measurement is a time-aligned series of NVMe and SATA queue depths, I/O pressure and CPU runnable delays during the release passes.

## Paired diagnostic

Default priority applied throughout. The same-device arm missed five delivery gates in two batches. The split arm missed one in one batch. Neither arm missed a status call. Writers completed 88.13 versus 92.22 syncs per second and 9,326 versus 9,992 hashes per second, respectively.

| Delivery p95 | Same median ms | Split median ms | Split faster / 32 | Median paired WAL change ms |
|---|---:|---:|---:|---:|
| O enqueue | 4.617 | 4.275 | 23 | −0.435 |
| P enqueue | 4.526 | 3.885 | 28 | −0.486 |
| O inbox | 15.211 | 13.667 | 27 | −1.578 |
| O frame ACK | 17.809 | 16.564 | 23 | −0.713 |

The split ACK miss in diagnostic batch 19 measured 29.282 ms against 27.851 ms. The union of WAL sync intervals occupied 24.605 ms. The largest measured runnable wait around a contributing sync was 1.495 ms. These times overlap. This was a separate observation from release batch 17.

**Evidence limitation.** Qualification exited 1. The launcher subsequently exited 2 because 28 messages lacked an ACK marker and one lacked an enqueue marker. All six returned files matched their published hashes. Independent rescoring reproduced every release decision. All 6,400 diagnostic deliveries were retained and all 256 delivery p95 ranks had complete ordered markers. The strict full trace remains incomplete. No missing marker was fabricated and no trial was retried.

## Scope

In [Phase 48](PHASE48.md), WAL syncs occupied 96.94–99.42% of each missed diagnostic observation. Idle writer priority did not fix the misses. Phase 49 changes the physical location of the two synthetic competing files. No SQLite durability, application code, timing limit or writer pacing changes are part of this comparison.

Gangleri has one eligible drive. Its other disk holds protected station records and remains excluded. Tyr-lead used the approved shared Munin host with an NVMe scratch filesystem for both station databases and WALs and a separate SATA SSD for competing writes. The SATA SSD also hosts the OS. Writers use CPUs 0–1 and the foreground uses 2–3. These CPUs are non-exclusive. Results apply to this configuration and cannot qualify CPU-isolated Gangleri.

## Method

The [pinned launcher](https://github.com/Alex-Pennington/mARScom/blob/8232a63389b4f7b70026880b4186b69cf928f857/confirm49.sh) runs two consecutive passes on separate storage at default I/O priority. Each must pass all 192 batch checks and all 3,200 status calls under the [existing limits](CONFIRM46.md#batch-limits-and-misses). The [audit runner](https://github.com/Alex-Pennington/mARScom-audit/tree/ffbad7765fb375ff3e52d3f7beaa646ea50f3ad9/phase49) checks physical device identity, temporary directory placement and both open writer files.

A separate diagnostic compares 32 adjacent pairs with balanced client type and placement order. Each pair runs once with both competitors on the NVMe and once on SATA. The [verifier](https://github.com/Alex-Pennington/mARScom-audit/tree/b6417ad957643259c066cf1d63819566a43782bd/phase49) joins WAL intervals to each p95 observation and compares the time spent inside and outside sync calls. Instrumented results do not replace either release pass.

## Regression checks

[Baseline and browser evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/b6417ad957643259c066cf1d63819566a43782bd/phase49/evidence) covers 418 matching outcomes across 17 profiles, zero timing reviews and all five simulated browser cases. Controller refusal, protected traffic, round trip, kiosk authorization and relay passed. So did layer boundaries, API, 47 guide pages, station, scanner, SIS and three Network tests.

The first local baseline attempt rejected an edited pair helper before collection. The original helper was restored byte for byte and the device check moved into the foreground trial. The baseline manifest was unchanged. Only the corrected pin ran on Munin. The 13 storage, trace and confirmation tests passed. A single-filesystem smoke test checked both clients across 200 synthetic messages. The launcher refused this workspace for two-device qualification.
