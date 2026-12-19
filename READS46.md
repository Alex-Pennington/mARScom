# Phase 46 follow-up · Targeted message reads

[Initial attribution](PHASE46.md) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Archived evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/27d201eea3a294c3f7cb56a2575014a7f3404558/phase46reads) · [Paired results](https://github.com/Alex-Pennington/mARScom-audit/blob/27d201eea3a294c3f7cb56a2575014a7f3404558/phase46reads/evidence/comparison.json) · [Hosted runs](https://github.com/Alex-Pennington/mARScom/actions/runs/50540897695)

**GET now scales better with unrelated inbox history. Shared-host timing remains unqualified.** No deployment or radio changes. Continue tracking individual status, O inbox replay and delivery tails.

## Changes

[Apps 3fb1371](https://github.com/Alex-Pennington/mARScom-apps/commit/3fb1371b148ea06c25fe63603835484a6635ba33) limits single-message flags, reception, QSL, routing, frame ACK and receipt lookups to the requested message and any forwarded hop. List reads retain the original batched queries. [Network d264b8a](https://github.com/Alex-Pennington/mARScom-network/commit/d264b8a0ef17d2c4ef5073c9f97eb39cdea643e5) and the matching Apps store reuse fixed statements for messages, receipt associations and reception. Address lookup reuses the ordered exact-name and alias queries. The owning connections reset cursors and clear bindings after each read. No returned row is cached. Use these revisions together.

The audit verified external flag and address changes, exact-name precedence, ordered QSL and forwarded receipt removal. SQLite durability, schema, API responses, loopback polling cadence, CPU placement and qualification thresholds are unchanged.

## Lookup scaling

Four runs per build in ABBA then BAAB order, each with 30 requests per condition. A is the initial Phase 46 release. B is the targeted read candidate. Values are medians of run medians in milliseconds. The large case adds 5,000 unrelated records in each of three tables.

| History | A | B |
|---|---:|---:|
| Small | 1.316 | 1.321 |
| Seeded | 15.805 | 1.436 |

The candidate reduced the seeded median by 90.9%. The small case was essentially unchanged. In separate diagnostic runs, route CPU p95 went from 0.182 to 0.103 ms locally and from 0.069 and 0.094 to 0.032 and 0.032 ms on hosted runners. Local inbox observation p95 rose from 5.259 to 6.050 ms. ACK observation p95 rose from 3.636 to 4.348 ms.

## Release checks under writer load

| Run | Batch passes | Slow control status | Slow direct status |
|---|---:|---:|---:|
| Initial local A | 191/192 | 12 | 6 |
| Local B | 185/192 | 14 | 8 |
| Hosted B | 192/192 | 0 | 0 |
| Hosted repeat B | 192/192 | 0 | 0 |
| Interleaved local A | 184/192 | 12 | 12 |
| Interleaved local B | 192/192 | 22 | 10 |

Each row contains 1,600 status requests per client. The seven local B misses comprised two O enqueue, two O inbox and three frame ACK checks. The additional interleaved comparison tested each release at every client position with fresh writers, reversing order across rotations. A missed four enqueue, two inbox and two ACK checks. B passed all batch gates in this comparison. Its individual status misses rose from 24 to 32 across clients. The paired result does not erase the earlier failures. The evidence does not establish a reliable end-to-end improvement.

All 418 functional replay outcomes matched across 17 profiles. One replay timing check failed. O inbox p95 reached 21.233 ms against 20.820 ms. All 73 native, three Network and five browser cases passed. The bidirectional case made 352 API calls. Native layers, API, guide pages, controller, scanner and SIS contracts passed. The original 27 trace tests passed and the same verifier checked the candidate archive.

[Archive verification](verify-reads46.sh) reconstructs all gates including both interleaved builds. Both candidate-only and strict qualification exit 1. Keep the bench on its existing pins. Prioritize reducing individual status tails and isolating O replay variance before promotion.
