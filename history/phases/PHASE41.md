# Phase 41 · SQLite steps, preemption and startup

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Audit and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/f88a264292db559a8c5e326e63afa2c99cd28454/phase41) · [Per-request evidence](https://github.com/Alex-Pennington/mARScom-audit/blob/f88a264292db559a8c5e326e63afa2c99cd28454/phase41/evidence/calls.json) · [Stage totals](https://github.com/Alex-Pennington/mARScom-audit/blob/f88a264292db559a8c5e326e63afa2c99cd28454/phase41/evidence/breakdown.json) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50507450159)

**Timing qualification failed. Keep Network #6 open.** Eight of nine direct release misses came after the first request. Startup costs, SQLite execution and scheduling each contributed to observed delays in separate diagnostic requests. No single cause explains all spikes. Phase 41 changes only Audit and the index. The local release binary matches Phase 40 byte for byte.

## Release gates

| Client | Above 1.946039 ms | Peak ms | Batch checks passed |
|---|---:|---:|---:|
| Original | 9 / 4,800 | 3.618 | 283 / 288 |
| Direct | 9 / 4,800 | 3.884 | 285 / 288 |

Both hosted runners passed all 6,400 calls and all batch gates. Locally, the direct median was 0.557 ms on request 1 and 0.167 ms on requests 2–100. Batch 14 contained five direct misses. The peak came in batch 9 at request 13. [Phase 40](PHASE40.md) recorded four direct misses and a 36.270 ms peak. The lower peak this time came with more exceedances on the same code.

Both arms passed all batch status median and p95 gates. Direct missed one check each for enqueue, inbox and frame ACK, peaking at 10.254, 26.056 and 28.386 ms. Original missed two inbox and three ACK checks. Priority P enqueue passed throughout.

## Local matched diagnostics

The probe joined 9,600 status requests and 192 readiness replies across three hosts by socket and monotonic interval. Each matched request has ten SQLite steps, thread CPU, runnable wait and context switch measurements. Release calls use a separate uninstrumented binary. Trial numbers cannot be used to assign a probe cause to a release miss.

| Local diagnostic stage, both clients | Above reference | Handler largest interval among slow calls | Handler wait over 1 ms | Client wait over 1 ms |
|---|---:|---:|---:|---:|
| First readiness reply per station | 26 / 64 | 21 | 2 | 1 |
| First poll after both stations ready | 2 / 32 | 1 | 0 | 1 |
| Later polls | 26 / 3,168 | 9 | 1 | 11 |

- **Cold reads.** Each station prepared five statements during readiness and zero afterward. Receipt counts were the longest SQLite step on 16 of 26 slow readiness calls. Queue-state counts led on eight. In only five of the 21 handler-dominated cold calls did steps consume most of the handler. In the direct series, batch 7 station A spent 7.696 ms in usage within a 9.235 ms handler. All prepares and steps combined accounted for 1.383 ms. Three voluntary switches occurred in the handler. Their cause is unknown.
- **SQLite and preemption.** In direct diagnostic batch 2, first poll, receipt counting took 2.420 ms with 1.925 ms thread CPU, 0.497 ms runnable wait and one involuntary switch. In batch 8, poll 2, queue-state counting took 2.325 ms with 2.326 ms measured CPU and zero observed runnable wait. CPU measurement brackets the narrower step timer. Neither case establishes a disk stall.
- **Other delays.** On direct batch 2, poll 85, the handler took 3.888 ms, including 3.743 ms in the status head. All steps took just 0.065 ms. Across later slow calls, only three of nine handler-dominated requests spent most of their handler in SQLite steps. Eleven later slow calls had client runnable wait above 1 ms. Client and server intervals overlap.

Next instrument the status head around locking, reset and value extraction, plus BBS initialization and usage locks during readiness. Preserve the distinction between client wait, handler CPU and blocking. Keep durability, thresholds and placement unchanged.

## Verification and handoff

All 418 outcomes matched across 17 profiles with zero replay reviews. Replay p95 was 0.503 ms for status and 14.031 ms for priority O inbox. All 73 native tests, three Network suites, 16 audit tests, contracts, API, 47 guide pages, controller, scanner, SIS and five simulated browser cases passed.

The bench lead's [pair publication](https://github.com/Alex-Pennington/mARScom/commit/f74e9bc) passed offline receipt and negative checks. Software simulation used its station controller with the Phase 40 performance core and Web tests. The deployed core has separate pins. No station operation or deployment was performed here. [Issue #1](https://github.com/Alex-Pennington/mARScom/issues/1) remains the coordination channel for the bench lead's e17 and T6 work.

Run `bash verify-phase41.sh release41` in a fresh destination. Ordinary CI verifies the evidence and warns on timing failure. PHASE41_FULL=1 adds live software checks. PHASE41_CANDIDATE=1 enforces direct and replay gates. PHASE41_STRICT=1 adds the original client. Both timing modes return 1.
