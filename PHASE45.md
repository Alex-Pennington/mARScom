# Phase 45 · Socket delays, route selection, address resolution and delivery

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Method and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/38d0b534d213e645dcdc43c6a72bd5ca6a08ccdb/phase45) · [Request evidence](https://github.com/Alex-Pennington/mARScom-audit/blob/38d0b534d213e645dcdc43c6a72bd5ca6a08ccdb/phase45/evidence/calls.json) · [Release decisions](https://github.com/Alex-Pennington/mARScom-audit/blob/38d0b534d213e645dcdc43c6a72bd5ca6a08ccdb/phase45/evidence/summary.json) · [Hosted runs](https://github.com/Alex-Pennington/mARScom/actions/runs/50536519803)

**Timing qualification failed. Keep Network #6 open.** All 192 status batch checks passed, but 19 individual requests exceeded 1.946039 ms. Delivery passed 382 of 384 checks. Both misses were local. No application code changed.

## Release qualification

The [Phase 44](PHASE44.md) application and network revisions stayed fixed at 91b6652 and c81c152. Two GitHub runners built the release independently. The local run reused the same software pair and release binary. Each host ran eight control/direct/direct/control rotations under two unpaced write-and-sync loops. Only the status client varies. Each batch covers 100 status calls and 25 rounds of Z, O, P and R traffic. No thresholds, durability settings, placement or station pins changed.

| Run | Batch passes | Slow status calls | Peak status ms |
|---|---:|---:|---:|
| Local control | 95/96 | 8/1,600 | 6.577 |
| Local direct | 95/96 | 11/1,600 | 15.945 |
| Hosted, both arms | 192/192 | 0/3,200 | 0.498 |
| Hosted repeat, both arms | 192/192 | 0/3,200 | 0.412 |

The [two p95 misses](https://github.com/Alex-Pennington/mARScom-audit/blob/38d0b534d213e645dcdc43c6a72bd5ca6a08ccdb/phase45/evidence/delivery.json) were O inbox in control batch 3 (21.766 ms against 20.820) and P enqueue in direct batch 1 (16.208 ms against 11.793). Neither batch recorded throttling. The P batch had a 26.642 ms competing write-and-sync peak. The batch measurement cannot tie that write to the ranked request.

Phase 44 recorded 34 delivery misses and 12 slow status calls. This time delivery misses fell to two while individual status misses rose to 19. With an unchanged release and different shared-host conditions, these counts provide no evidence of a software fix.

## Diagnostic runs

Each release batch was followed by a separate instrumented run. These calls cannot explain a specific earlier release event. Times below are p95 / maximum in milliseconds, pooled across both client arms within each environment. Local has 3,200 calls of each type and hosted combines 6,400 of each type. Each interval is ranked independently. Overlapping measurements must not be summed.

All 19,200 diagnostic requests matched. None used the pending socket queue. The [pooled report script](https://github.com/Alex-Pennington/mARScom-audit/blob/38d0b534d213e645dcdc43c6a72bd5ca6a08ccdb/phase45/pooled.py) reproduces these timings and peak counters.

| Interval | Local | Hosted |
|---|---:|---:|
| Status wait for readable | 0.175 / 7.490 | 0.099 / 0.576 |
| Status read after readiness | 0.033 / 1.611 | 0.018 / 0.059 |
| Status decode | 0.053 / 12.339 | 0.028 / 0.064 |
| Message connect | 0.135 / 6.217 | 0.075 / 0.322 |
| Message send after writable | 0.361 / 9.240 | 0.133 / 0.363 |
| Route selection | 0.202 / 12.033 | 0.065 / 1.972 |
| Policy checks | 0.039 / 1.869 | 0.011 / 0.078 |
| Station address lookup | 0.009 / 1.005 | 0.005 / 0.041 |
| Enqueue mutex wait | 0.001 / 0.119 | 0.001 / 0.172 |
| Insert and event | 0.142 / 19.902 | 0.046 / 0.428 |
| Enqueue commit and transaction return | 2.386 / 15.350 | 0.202 / 1.132 |
| Enqueue commit to attempt start | 0.914 / 30.994 | 0.478 / 1.372 |
| Attempt transaction to handoff | 2.271 / 33.698 | 0.375 / 1.881 |
| Receiver transaction | 2.109 / 18.321 | 0.245 / 1.730 |
| ACK transaction | 2.578 / 51.962 | 0.739 / 1.852 |
| Receiver commit to inbox observation | 5.531 / 72.620 | 2.028 / 4.637 |
| ACK commit to observation | 3.795 / 69.663 | 1.984 / 4.988 |

### Where time went

- **Sockets and scheduling.** The 9.240 ms send recorded 9.175 ms runnable wait and only 0.069 ms CPU. The slowest status decode recorded 7.033 ms runnable wait and 5.352 ms CPU. Waiting for readability includes the server's work. For status the longest positive gap from server write completion to observed readiness was 1.847 ms locally.
- **Routing.** The 12.033 ms route lookup consumed 11.863 ms worker CPU with 0.140 ms runnable wait. Station identity lookup peaked at 1.005 ms in a different call. Profile route selection first. The measurements do not support changing address caching.
- **Post-lock work.** Three of four diagnostic O/P sends over their respective enqueue screening thresholds spent their largest interval in transaction return. The 15.350 ms peak used 0.233 ms worker CPU and 0.035 ms runnable wait. This leaves substantial time unaccounted for within the transaction boundary. The probe does not identify a particular SQLite operation or disk flush.
- **Observation.** In five of ten slow diagnostic O inbox examples, the longest interval was after receiver commit. Across all precedences one receiver committed at 6.281 ms, but the client observed the inbox at 78.900 ms. The client checks inbox before ACK, so the 69.663 ms ACK observation lag on that same message overlaps the inbox delay.

Next, separate poll sleep, scheduling and get-handler time on the same message. Trace SQLite execution and sync inside the attempt and ACK transactions, and measure route selection CPU by substep. Preserve durability and the existing gates.

## Verification and scope

All 418 baseline outcomes matched across 17 profiles. Contracts passed for native layers, API, 47 guide pages, controller, scanner and SIS. All 73 native, three Network and 18 trace verification tests passed. Five simulated browser cases covered refusal without a controller, protected traffic, bidirectional delivery, standing grant revocation and relay. The bidirectional case made 348 API calls and validated successful replies against the API schema.

[Archive verification](verify-phase45.sh) recomputes decisions, checks the previous 34 delivery misses and validates all trace partitions. PHASE45_CANDIDATE=1 enforces direct-client gates and replay. PHASE45_STRICT=1 includes the original client. Ordinary archive verification can succeed while timing qualification fails.

Only Audit and the suite index changed. [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7874233728) leaves e17 and T6 with tyr-lead.
