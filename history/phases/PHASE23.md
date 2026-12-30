# Phase 23 · CPU placement under writer load

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/7d867654c3033c65307a5acaacee2920ee82fd43/phase23) · [Hosted run](https://github.com/Alex-Pennington/mARScom/actions/runs/50399081828) · [Bench tracking](https://github.com/Alex-Pennington/mARScom/issues/1)

[Apps 3bda610](https://github.com/Alex-Pennington/mARScom-apps/commit/3bda61060dfac692a11e6097f45251bb7c7da0c5) installs an optional Linux launcher for the core, client and other cooperating processes. All other source pins carry forward from Phase 22. The core implementation, worker count, API, ACK policy, SQLite durability and timing limits are unchanged.

## Deployment

Choose two disjoint CPU sets within the allowed affinity and check the CPU quota and physical topology. Launch the appliance and polling client in the foreground set. Start competing jobs in the background set. The [Apps guide](https://github.com/Alex-Pennington/mARScom-apps/blob/3bda61060dfac692a11e6097f45251bb7c7da0c5/appliance/README.md#linux-cpu-placement-for-a-busy-host) gives the commands.

The test kept both the release core and client on logical CPUs 0 and 1. Two competing writers alternated between those CPUs and CPUs 2 and 3 in a balanced crossover. The launcher only changes the affinity inherited by each command. Existing services, unrelated processes and kernel work can still compete. The results apply to this four-CPU layout. No scheduling changes were made on the stations.

## Status and delivery

Each host ran six batches per condition using the same release executable. Each batch included 100 fresh status connections and 100 deliveries. The p95 status limit is 1.946 ms. Delivery gates use the second slowest of 25 ACP127-O messages per batch.

| Host and layout | Status p95 passes | Median batch p95 | Worst batch p95 | Delivery passes |
| --- | ---: | ---: | ---: | ---: |
| Local shared | 0/6 | 3.818 ms | 5.862 ms | 9/18 |
| Local split | 3/6 | 1.631 ms | 2.443 ms | 16/18 |
| Hosted shared | 0/6 | 2.819 ms | 2.961 ms | 18/18 |
| Hosted split | 6/6 | 0.451 ms | 0.563 ms | 18/18 |

The split reduced the median batch p95 by 57% locally and 84% on GitHub. Every status median passed. Neither host recorded a CPU quota throttle during these comparisons. The worst local split inbox and ACK p95 values reached 33.916 and 45.908 ms respectively.

For repeated polling, keep a persistent connection when possible. In a separate local diagnostic with both writers on other CPUs, persistent connections passed all 12 status p95 batches across two client layouts. Fresh connections passed 10/12. The single-CPU layout passed 6/6 fresh batches in that diagnostic but only 2/6 when the full release sequence was repeated, with 13/18 delivery passes. There is insufficient evidence to recommend a single application CPU. These secondary experiments do not replace the original gates.

## Where the ACK waits

The instant loopback modem worker waits for work, acquires the receiving port and feeds the sender's receive callback in seven-byte chunks on the same thread. A separate sender receive thread never wakes in this path. The diagnostic executable matches modem events to the client's synthetic message ID and samples Linux scheduler counters. Trace timings are separate from release gates.

Each cell shows p95 in ms over 600 diagnostic deliveries across four precedences.

| Interval | Local shared | Local split | Hosted shared | Hosted split |
| --- | ---: | ---: | ---: | ---: |
| Queue to modem wake | 1.171 | 1.052 | 0.847 | 0.209 |
| Runnable delay around wake | 1.220 | 1.004 | 0.855 | 0.204 |
| Wake to port entry | 0.076 | 0.112 | 0.023 | 0.032 |
| Port entry to ACK recognition | 6.276 | 5.596 | 3.121 | 1.213 |
| Cumulative sender lock acquisition | 5.130 | 5.144 | 2.672 | 0.755 |
| Recognition to committed ACK | 5.849 | 4.505 | 2.310 | 1.075 |
| Commit to client observation | 8.510 | 5.590 | 5.463 | 2.819 |

The longest local split handoff was 8.923 ms with 8.911 ms of runnable delay. In a different delivery, batch 6 R trial 6, the sender committed at 11.404 ms but the client observed the ACK at 83.744 ms. The next investigation should correlate the client poll with server queueing and scheduler wait on the very same request.

The scheduler counters cover the intervals around the timestamps. Lock acquisition can include scheduling time and the intervals overlap. Adding or subtracting the p95 values would misstate the delay. On the hosted shared run, the longest modem handoff took 2.756 ms with 2.750 ms of runnable wait. The slowest client ACK in that run took 42.666 ms, including 33.848 ms between recognition and commit. CPU contention explains part of the tail. The commit interval needs separate investigation.

## Verification

Run `bash verify-phase23.sh release23` with a new destination. Use `PHASE23_STRICT=1` to reject replay or split-placement timing reviews. Shared controls are reported alongside the deployment results. Use `PHASE23_FULL=1` for live software suites. The [placement workflow](../../.github/workflows/placement.yml) reproduces the competing-writer experiment.

**Strict timing qualification failed. Keep Network #6 open.** Three p95 reviews came from the baseline replay (status 6.860 ms, O inbox 24.071 ms and O ACK 30.677 ms). Five more came from the local split comparison (three status, one inbox and one ACK). The shared controls and secondary diagnostics are reported separately.

All 418 functional outcomes matched across 17 baseline profiles. Layer, API, guide, controller, scanner and SIS contracts passed. All 73 native tests, four queue cases, dispatch rollback, worker lifecycle, parallel reader, status CLI, placement and trace validation checks passed. All five simulated browser cases passed. Local runs reused the Phase 22 release executable after confirming the assembled changes were confined to installer metadata, the launcher and documentation. GitHub built the release and probe from the new checkout.

Live station acceptance belongs to the bench agent in [issue #1](https://github.com/Alex-Pennington/mARScom/issues/1).
