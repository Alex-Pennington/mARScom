# Phase 19 · Shared-host dispatch

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Measurements and methods](https://github.com/Alex-Pennington/mARScom-audit/tree/f16943fd9ac9f2bd5c0fde997810fb22ffde113b/phase19) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50385411457)

**Partial resolution.** Instant loopback now persists the dispatch attempt and event together before the modem receives bytes. Sender WAL syncs fell from 2,022 to 1,623 in 400 diagnostic deliveries. A refusal stays queued. An event-write failure rolls back both writes. SQLite durability, airtime authorization, ACK semantics, polling and review thresholds are unchanged.

## Results

Worst batch p95 values in ms for ACP127-O. Each row uses six batches, with rank 24 of 25 per stage in each batch. Runs with different background traffic are separate experiments.

| Condition | Phase 18 inbox → Phase 19 | Phase 18 ACK → Phase 19 | Checks passed |
| --- | ---: | ---: | ---: |
| CPU competitor | 19.775 → 14.739 | 22.091 → 15.998 | 18 → 18 |
| Same disk | 12.580 → 13.479 | 15.168 → 18.823 | 18 → 18 |
| Local writer sharing a CPU | 20.783 → 12.504 | 31.749 → 18.207 | 17 → 18 |
| Hosted writer sharing a CPU | 8.192 → 7.846 | 13.501 → 10.043 | 18 → 18 |

The same-disk follow-up during a simulated browser run passed 15/18, with two inbox misses and one ACK miss. Worst p95 reached 45.126 ms for inbox and 48.966 ms for ACK. CPU-only passed 18/18. Network #6 remains open.

With a build and browser simulation active, 124 of 158 diagnostic requests overlapping quota throttling exceeded 27.851 ms to ACK, compared with 18 of 642 others. After compilation and native tests finished, 5 of 800 requests exceeded that duration. CPU and storage both matter. The measurements do not establish a single cause for every delay.

## Baselines and contracts

The live Phase 1 network replay matched 418/418 outcomes in 17 profiles. O p95 measured 3.051 ms to enqueue, 11.672 ms to inbox and 16.053 ms to ACK. The status API had one timing review before dispatch (2.916 ms p95, limit 1.946 ms). Under build load, both releases showed status reviews. Strict timing qualification remains outstanding.

All 73 native tests, four queue tests, a dispatch rollback test and five simulated browser cases passed. Verification covered native layers, API bindings, 47 guide pages, controller, scanner and SIS. No physical lab tests were run.

## Release and operation

Use [Network ab89b60](https://github.com/Alex-Pennington/mARScom-network/commit/ab89b6009d601595c84c067c1239290d4e6e7b9e) with [Apps a46aec7](https://github.com/Alex-Pennington/mARScom-apps/commit/a46aec73944b758eef532647640dda22bcf453a0). Other implementation pins carry forward from Phase 18. Run `bash verify-phase19.sh release19` with the [workflow dependencies](../../.github/workflows/performance.yml). For the smaller timing workspace use `bash prepare-dispatch.sh storage19`.

Use the [shared-host procedure](https://github.com/Alex-Pennington/mARScom-audit/tree/f16943fd9ac9f2bd5c0fde997810fb22ffde113b/phase19#verification-and-reproduction) to coordinate builds, simulator jobs and timing runs through one lock directory. The storage check now requires capacity for a third CPU before starting. Defer competing builds and simulations for latency-sensitive operation. The lock coordinates participating processes only. Follow up by correlating slow requests with scheduling outside SQLite and checking the pre-send status path separately. Hardware validation stays with the bench agent.
## Final comparison after the simulator stopped

The final runner exited 1. All 36 CPU and same-disk checks passed, with worst inbox p95 of 11.778 and 14.412 ms respectively. All six Phase 19 status batches passed both limits. The shared-CPU comparison passed 17/18 on Phase 19 and 18/18 on Phase 18. In the fifth candidate batch the inbox p95 was 23.183 ms against 20.820 ms. Trial 25 spent 17.282 ms reaching enqueue. Trial 7 reached enqueue in 3.728 ms but took 29.875 ms to reach inbox. The window recorded no quota throttling. These were uninstrumented timings, so the individual causes remain unproven.

Keep Network #6 open. The next diagnostic should time API queueing, core lock acquisition and persistence separately on the same slow requests. Keep diagnostic overhead out of release timing checks.
