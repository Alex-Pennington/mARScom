# Phase 39 · Status handler and worker timing

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Audit and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/9883c5fcb92765b5e24d5b20ad3256ada971655b/phase39) · [Per-call evidence](https://github.com/Alex-Pennington/mARScom-audit/blob/9883c5fcb92765b5e24d5b20ad3256ada971655b/phase39/evidence/calls.json) · [Hosted runs](https://github.com/Alex-Pennington/mARScom/actions/runs/50495199465)

**Individual qualification failed.** The direct audit client passed all 288 batch checks. Three of 4,800 calls exceeded the 1.946039 ms reference. Keep Network #6 open. No change to the production handler, CPU defaults, durability or thresholds.

| Release client | Slow calls | Peak ms | Batch checks passed |
|---|---:|---:|---:|
| Original | 19 / 4,800 | 16.370 | 285 / 288 |
| Direct loopback | 3 / 4,800 | 5.238 | 288 / 288 |

All misses occurred locally. Direct batch 2 trials 1 and 2 measured 5.238 and 2.543 ms. Batch 15 trial 56 measured 2.048 ms. The control missed status p95 at 2.172 ms, priority O inbox p95 at 21.648 ms and O frame ACK p95 at 31.113 ms. Both hosted runners passed. The Phase 38 wider layout was outside this comparison.

## Matched diagnostics

A separate replica joined 9,600 requests to their worker timelines. It preserved the release binary and logged no SQL text. The 14 slow traces comprised nine dominated by handler time, two before accept, two in client decode and close, and one between accept and handler entry. They show mechanisms that can produce spikes. They cannot identify a cause for the separate release calls.

| Local median, µs | Control | Direct |
|---|---:|---:|
| Handler elapsed | 134.86 | 127.16 |
| Handler thread CPU | 130.57 | 125.16 |
| SQLite prepare and step elapsed | 98.31 | 90.33 |
| SQLite thread CPU | 88.52 | 83.44 |
| Initial field and usage JSON construction | 5.43 | 5.25 |
| Remaining lookups, serialization and return | 47.12 | 40.42 |

SQLite timings are nested in the handler. Each local arm had a median six prepares and ten steps per call. Three prepares were in usage and three in the remaining lookups. Five of the nine handler-dominated traces spent more than half the handler interval in prepare or step. Direct batch 14 trial 30 spent 2.322 ms in the handler but only 0.076 ms inside these SQLite calls. The final response group includes advisor, duty and device lookups, so that interval cannot be assigned to JSON alone.

Direct batch 14 trial 5 recorded 3.109 ms of runnable wait around the listener poll. Poll returned before the client finished sending. The wait spans time before the request and cannot be charged entirely to wakeup. In batch 15 trial 1, poll returned 0.094 ms after connect. Handler CPU was 4.852 ms, scheduler wait 0.925 ms and elapsed handler time 5.780 ms. Never add SQLite wall time to those counters.

Next compare prepared-statement reuse for usage and duty queries while checking that changing queue counts and rolling-window expirations stay current. Separate final serialization from the remaining station lookups before attributing the tail to response construction.

## Verification

The baseline replay matched 418 outcomes in 17 profiles with zero timing reviews. Status p95 was 0.466 ms, O enqueue 1.974 ms, inbox 10.624 ms and frame ACK 11.869 ms. All 73 native tests, both standalone Network tests, seven attribution tests, contracts, API, 47 guide pages, controller, scanner and SIS checks passed.

Five simulated browser cases passed. On a second run the controller-refusal test submitted while the form was loading. The application blocked the send safely. The test now waits for the existing compose-ready signal before testing refusal. The full browser rerun passed. Subsequent changes covered engineering meter collection and its tests. [Engineering e17](../../STATIONS.md#issue-3--engineering-e17) has its own bench evidence requirements. T6 remains with the bench agent.

Run `bash verify-phase39.sh release39` in a fresh destination to reproduce archived decisions. PHASE39_FULL=1 adds live software suites. PHASE39_CANDIDATE=1 requires a clean replay and direct arm. PHASE39_STRICT=1 adds the control. Both qualification modes return 1. Ordinary CI verifies the archived measurements and warns about the failed decision.
