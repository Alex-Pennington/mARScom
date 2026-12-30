# Phase 38 · Correlated status timing

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/c73d7ced006811db7c36a584552c0ea833aaaf5e/phase38) · [Individual calls](https://github.com/Alex-Pennington/mARScom-audit/blob/c73d7ced006811db7c36a584552c0ea833aaaf5e/phase38/evidence/calls.json) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50492439333) · [Coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**Individual qualification failed.** Keep Network #6 open. The wider placement reduced local exceedances to one in a 1,600-call follow-up. That request reached 2.931219 ms in batch 2, trial 3 against the unchanged 1.946039 ms reference. No station change is recommended.

## Release measurements

| Comparison | Foreground CPUs | Calls above reference | Peak ms | Batch checks passed |
|---|---|---:|---:|---:|
| Phase 37 historical | 2,3 | 4 / 4,800 | 6.489 | 288 / 288 |
| Original client | 2,3 | 13 / 4,800 | 6.939 | 287 / 288 |
| Direct client | 2,3 | 5 / 4,800 | 25.765 | 288 / 288 |
| Local follow-up, direct | 2,3 | 7 / 1,600 | 3.090 | 95 / 96 |
| Local follow-up, direct | 2,3,4 | 1 / 1,600 | 2.931 | 96 / 96 |

Every exceedance was local. The two hosted runners saw zero in 6,400 release calls. The local control missed status p95 at 2.911 ms. The follow-up two-CPU arm missed it at 2.013 ms. All delivery checks passed. The direct client reduced the median of batch medians locally from 0.264 to 0.240 ms and on the hosted runners from 0.127 to 0.111 and 0.283 to 0.251 ms. Four of its initial five slow calls clustered in local batch 3, including the worst at trial 42. The lower typical cost gives no guarantee about the worst case.

The direct Audit client uses numeric IPv4, pre-encoded status bytes and bounded reads. It preserves fresh connections, validation, timeout and close. The application and browser continue to use their existing clients. The [experimental launcher](unpaced-host.sh) now accepts wide on hosts exposing CPUs 0 through 4. It allows foreground work on 2,3,4 and keeps the two unpaced writers on 0 and 1. The local quota remained four CPUs with zero recorded throttles. The wider layout has only one local comparison.

## Where time went

The [four historical calls](https://github.com/Alex-Pennington/mARScom-audit/blob/c73d7ced006811db7c36a584552c0ea833aaaf5e/phase38/evidence/prior.json) have no server stamps. New probes join both sides of the same connection by port pair and monotonic interval. All 12,800 diagnostic calls matched. Release timings come from separate uninstrumented runs. No diagnostic trace identifies the cause of a particular release spike.

- In the first 9,600 traces, 11 of 14 slow requests spent the largest interval in handler execution and response construction. Three spent it before accept.
- In the local follow-up, four of seven slow two-CPU probes were handler-dominated. One spent 1.774 ms waiting to run during a 2.686 ms handler interval. Another consumed 2.985 ms of thread CPU over approximately 2.984 ms wall time with only 0.014 ms runnable wait. Counter sampling brackets a slightly wider interval. Both active work and scheduling deserve investigation.
- The three slow wider probes had different longest intervals, one before accept, one between accept and handler entry, and one between response readiness and client receipt. The last recorded 2.258 ms of client runnable wait in a 2.367 ms call. Counters overlap elapsed spans.

Next instrument counts, usage queries and JSON construction within the handler and worker wakeup before accept. Confirm any improvement across independent local windows before changing defaults.

## Verification

All 418 outcomes matched across 17 baseline profiles with zero timing reviews. Unloaded status p95 was 0.537 ms and O frame ACK p95 was 15.996 ms. The paired source check, seven negative cases, contracts, API, 47 guide pages, scanner, controller, SIS, 73 native tests, both Network tests, queue, dispatch, admission, worker, launcher and eight evidence tests passed. Five simulated Chromium cases passed across protected-send refusal, messaging, kiosk grants, relay and protected traffic. T6 remains with the bench agent.

Run `bash verify-phase38.sh release38` with a fresh destination to verify the archive. PHASE38_FULL=1 adds live software suites. PHASE38_CANDIDATE=1 requires clean direct release and follow-up results and a clean replay. PHASE38_STRICT=1 also checks the original control. Both qualification modes return 1 on this evidence. Ordinary CI reports the decision separately from archive integrity.
