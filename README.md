# mARScom

**This is the branch `pr1`, for pre-release 1. It is not ready for testers. Read [PR1.md](PR1.md) first.**

**[Current roadmap, 2026-12-26](ROADMAP.md)** · [Station integration and bench handoff](STATIONS.md) · [Coordination #20](https://github.com/Alex-Pennington/mARScom/issues/20) (succeeds [#1](https://github.com/Alex-Pennington/mARScom/issues/1))

**[Issue 3 · Modem-only engineering test](https://github.com/Alex-Pennington/mARScom/issues/3)**

[Bench handoff and telemetry](STATIONS.md#issue-3--engineering-e17) · [Release receipt](station-candidate.json) · [Coordination](https://github.com/Alex-Pennington/mARScom/issues/20)

Engineering e17 compares fresh payloads in both directions through the existing station gates and far-end SDR. A burst ID joins private CAT, waveform, timing, SDR and decoder records. All 198 standalone vector checks passed. Live evidence remains with the bench lead. The [Pi cluster](https://github.com/Alex-Pennington/greybeard-pi-cluster) workload is limited to offline prechecks and exploratory short runs.

**[Combined modem pin and Pi intake](PI-MODEM.md)**

**Pi qualification 5/5. Cluster accepted 274/274 records.** [Primary results](PI-MODEM.md#replacement-pin-review) include 79 passing and 12 failing exploratory runs. [Verified 274 unique task IDs](https://github.com/Alex-Pennington/mARScom-audit/tree/af1c6e0246a24d88824d5de5e7b74134ce24ef3a/pi-short/full-110-55) and x86 comparison are documented separately.

**Latency track stopped (Alex, 2026-12-22).** The timing "failures" in Phases 33–51 are review flags, not faults. [Phase 10](https://github.com/Alex-Pennington/mARScom-audit/blob/2cdc1397ca95ef3921ff723847f00156e42f16c9/phase10/audit.py#L87) set each review limit at baseline × 1.25 + 1 ms on 25- or 100-trial loopback samples, and kept a separate hard limit from the Phase 1 baseline ([limits](https://github.com/Alex-Pennington/mARScom-audit/blob/2cdc1397ca95ef3921ff723847f00156e42f16c9/phase10/report/measurements.csv)). No hard limit was ever breached, and every functional check passed. Status calls have no hard limit at all. The per-call status check that Phase 37 added compares single calls against a p95-derived review limit, so occasional exceedances are expected. Reopen this track only if a hard limit fails.

**[Phase 51 · WAL allocation and status latency](PHASE51.md)**

Priority O inbox met its limit in all 128 local batches. With default writer I/O all delivery gates passed, but 36 of 6,400 status calls exceeded the limit. WAL reservation did not eliminate stalls. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) was [closed on 2026-12-20](https://github.com/Alex-Pennington/mARScom-network/issues/6#issuecomment-7896242403) on its original ACP127-O inbox criterion only. Both broader release qualifications still fail on individual status latency and priority P review. Earlier phases below record the issue as open at the time.

**[Phase 50 · WAL flushes and host pressure](PHASE50.md)**

The NVMe station pair missed seven delivery checks. Moving the pair to SATA missed 17. In the NVMe diagnostic, 232 of 235 long WAL syncs occurred in one batch with little scheduler wait. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) remains open.

**[Phase 49 · Independent storage on Munin](PHASE49.md)**

Separate writer storage passed 380/384 batch checks and all 6,400 status calls. Pass 2 missed four delivery limits in batch 17. The paired diagnostic found five misses on shared storage and one on separate storage. All scored delivery ranks were verified despite 29 incomplete trace sequences. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) remains open.

**[Phase 48 · Gangleri WAL and scheduler traces](PHASE48.md)**

All 6,400 status calls passed. The isolated candidate met 366 of 384 batch limits. Idle writer priority failed to resolve delivery latency. WAL syncs covered 96.94–99.42% of the eight missed observations in a separate paired trace. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) remains open.

**[Phase 47 · Gangleri and Network #6](PHASE47.md)**

[New launcher](confirm47.sh) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/f0c1c13cb45235c86f6b8c6bd6a85f25353e2d31/phase47) · [Station coordination](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7885240797)

**[Gangleri service isolation](PHASE47.md#gangleri-service-isolation)** cleared all 6,400 status calls. The two passes met 372 of 384 batch limits. Three batches accounted for all 12 delivery misses. All ten services returned to their original CPU placement with no new restarts. **Network #6 remains open.**

**Phase 46 · Consecutive release checks**

[Results](CONFIRM46.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/4b25fd70a70339492ffa8b9b6672511bbed12680/phase46confirm) · [Local launcher](confirm46.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Two hosted runners passed twice each with no misses in 768 batch checks and 12,800 individual status calls. Across four passes on the shared VM, [12 of 768 batch checks failed](https://github.com/Alex-Pennington/mARScom-network/issues/6#issuecomment-7878404224), including four priority O inbox misses. Another 76 of 12,800 individual status calls exceeded the limit. [Breakdown by gate](CONFIRM46.md#batch-limits-and-misses). Timing remains unqualified.

**[Gangleri failed both passes](CONFIRM46.md#gangleri-shared-station).** The 100 µs preflight passed. On this shared station, 26 of 384 batch checks missed delivery limits, including 11 inbox misses. Separately, 18 of 6,400 status calls exceeded 1.946039 ms. [Saga stopped during setup](CONFIRM46.md#saga-setup-failure). Network #6 remains open.

**Phase 46 follow-up · Durable writes and host timing**

[Results](WRITES46.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/181e6049c4faa96f0f3b52c773f0797e51e4fe1b/phase46writes) · [Verify](verify-writes46.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Write statement reuse reduced SQL preparation. The replay passed all 418 outcomes and timing checks. Shared-host qualification failed. A fixed-response loopback control also exceeded the individual status limit locally. In a separate hosted diagnostic, WAL sync took 649 ms on one ACK. Bench pins remain unchanged.

**Phase 46 follow-up · Targeted message reads**

[Results](READS46.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/27d201eea3a294c3f7cb56a2575014a7f3404558/phase46reads) · [Verify](verify-reads46.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Single-message GET with seeded history fell from 15.805 to 1.436 ms. The candidate passed both hosted runs and all batch gates in the interleaved comparison. Individual local status spikes, seven local delivery misses and one replay timing miss keep qualification open. All 418 functional outcomes, contracts and five simulated browser cases passed.

**Phase 46 · Polling, route CPU and SQLite durability**

[Findings](PHASE46.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/6baf42dce5897dbece5bd5780cd2b1b9b94b2b20/phase46) · [Verify](verify-phase46.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

One local enqueue gate and 18 individual status requests missed their limits. Both hosted runs passed. The slowest inbox observation required one GET with no retry sleep. Address-book lookup dominated the slowest route by CPU. WAL sync took most of the time in 12,492 of 12,800 local transactions. All 418 replay outcomes, contracts and five simulated browser cases passed.

## Earlier releases

**Phase 45 · Socket timing, routing and post-lock delivery**

[Findings](PHASE45.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/38d0b534d213e645dcdc43c6a72bd5ca6a08ccdb/phase45) · [Verify](verify-phase45.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Timing qualification failed locally on two delivery checks and 19 individual status requests. Both hosted runs passed. Traces separate runnable waits during sends, CPU time in route selection and delays after receiver commit. All 418 replay outcomes, contracts and five simulated browser cases passed.

**Phase 44 · API admission, worker scheduling and dispatch**

[Findings](PHASE44.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/834799410328daaf64320f4f36a77515b0d7ca3e/phase44) · [Verify](verify-phase44.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Timing qualification failed. All status batch checks passed, but 12 individual calls and 34 delivery checks missed their limits. The 57 ms historical spike remains unattributed. New traces show slow client sends, route processing and response reads. All 418 replay outcomes, contracts and five simulated browser cases passed.

**Phase 43 · BBS startup, receipt counts and delivery commits**

[Findings](PHASE43.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/e8764df2b0be046e928dd1d8610cbc170b94221e/phase43) · [Verify](verify-phase43.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

The BBS startup regression test passed and receipt counts now use the receipt index. The audit reconstructed all 43 prior delivery misses. Eight delivery gates and two status p95 gates missed locally. Timing qualification failed. All 418 replay outcomes, contracts and five simulated browser cases passed.

**Phase 42 · Status locks, SQLite cursor work and BBS startup**

[Findings](PHASE42.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/625aafdb0c57eeac2b24c9121a58b27615b215ff/phase42) · [Verify](verify-phase42.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Timing qualification failed. Two cold replies waited on the shared BBS registry during peer startup. Seven direct release calls exceeded the limit later, and 43 delivery checks missed their gates. All 418 baseline outcomes, contracts and five simulated browser cases passed.

**Phase 41 · SQLite steps, preemption and startup**

[Findings](PHASE41.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/f88a264292db559a8c5e326e63afa2c99cd28454/phase41) · [Verify](verify-phase41.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Timing qualification failed. Nine of 4,800 direct status requests exceeded the reference locally, eight after the first poll. All 418 replay outcomes matched without timing reviews. Contracts and five simulated browser cases passed.

**Phase 40 · SQLite statement reuse**

[Findings](PHASE40.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/91ce1c5c16eb51d78ba35c07b694fa97cc2cbddd/phase40) · [Verify](verify-phase40.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Qualification failed. Statement reuse cut median handler CPU time by 53%. Four of 4,800 direct calls exceeded the reference locally. All 418 outcomes matched with one inbox timing review. Contracts and all five simulated browser cases passed. Station pins remain unchanged.

**Phase 39 · Status handler and worker timing**

[Findings](PHASE39.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/9883c5fcb92765b5e24d5b20ad3256ada971655b/phase39) · [Verify](verify-phase39.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Individual qualification failed. The direct client passed all 288 batch checks but three of 4,800 calls exceeded the reference locally. All 418 replay outcomes matched with no timing reviews. Contracts and five simulated browser cases passed.

**Phase 38 · Correlated status timing**

[Findings](PHASE38.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/c73d7ced006811db7c36a584552c0ea833aaaf5e/phase38) · [Verify](verify-phase38.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Individual qualification failed. The wider foreground placement reduced local spikes from seven to one in 1,600 calls per arm. All 12,800 diagnostic calls matched across client and server. Baseline replay, contracts and five simulated browser cases passed. The placement remains opt-in and T6 stays with the bench agent.

**Phase 37 · Individual status latency**

[Findings](PHASE37.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/141c2714cb21be22cb09f91d77e21c5dd539de6c/phase37) · [Verify](verify-phase37.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Individual qualification failed. The four-CPU dual layout passed 288/288 batch checks but four of 4,800 calls exceeded the status reference locally. Both replays matched all 418 outcomes. The original O frame ACK timing review remains visible. Contracts and five simulated browser cases passed. T6 stays with the bench lead.

**Phase 36 · Unpaced shared CPU status latency**

[Findings](PHASE36.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/fbf4f9ab403b27c319e1f598375d1eae7d4585dc/phase36) · [Launcher](unpaced-host.sh) · [Verify](verify-phase36.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

The opt-in spread configuration passed 288/288 timing checks with unpaced writers. Worst status p95 was 1.853 ms against 1.946 ms. Network #6 stays open for default-layout misses and individual spikes. All 418 baseline outcomes, contracts and five simulated browser cases passed. T6 remains with the bench lead.

**Phase 35 · Shared CPU status latency**

[Findings](PHASE35.md) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/fcfcc09a6a9d6acb1836094165cd71480e036d2a/phase35) · [Verify](verify-phase35.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Paced background jobs passed 288/288 timing checks. Worst status p95 was 1.111 ms against 1.946 ms. Background compute throughput fell 14–36%. Nine unpaced status checks missed, so Network #6 remains open. Baselines, contracts and five simulated E2E cases passed. The bench agent leads T6 through Issue #1.

**Phase 34 · Loaded priority P and CPU isolation**

[Findings](PHASE34.md) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/2dcbed1416e0b1bd182abffc9a8fca1d208387db/phase34) · [Isolated launcher](isolated-host.sh) · [Verify](verify-phase34.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

All 192 loaded priority P checks passed. The opt-in launcher uses compact, split3 or dual3, each with 432/432 passes across nine runs. Network #6 stays open for 17 status misses on overlapping CPUs. All 418 baseline outcomes, 73 native tests and five simulated browser scenarios passed. The bench agent leads T6 through issue 1.

**Phase 33 · Network timing and priority P**

[Findings](PHASE33.md) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/7752b405b5d21163111f488d95b0ee48c73d6178/phase33) · [Check a local placement](qualified-host.sh) · [Verify](verify-phase33.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Across six runs, compact, split3 and dual3 each passed 288/288 timing checks. The follow-up priority P replay p95 was 2.306 ms against an 11.793 ms limit. One shared idle batch exceeded the P limit under load. Network #6 remains open with 37 follow-up reviews across the five other layouts. Use the [confirmation checks](PHASE33.md#confirmation-run) before selecting a layout. All 418 baseline outcomes, 73 native tests and five simulated browser scenarios passed. The station and core release IDs are unchanged.

**Phase 32 · Shared-host timing and paired station harness**

[Results and throughput](PHASE32.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/e2b09e7058b24e1541471fd1d3301a04fb602903/phase32) · [Verify](verify-phase32.sh) · [Prepare the suite](prepare-suite.sh) · [Ownership map](station-files.txt)

All 21 prior reviews were reconstructed. Hosted alternatives passed 480/480 checks. Strict qualification remains open with 47 timing misses and one replay review. All 418 baseline outcomes and five simulated browser scenarios passed. Station and core are now built together from pinned suite inputs. Bench validation is pending.

**Phase 31 two-CPU scheduling**

[Findings](PHASE31.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/26d1440b66ec62089691c4da52b1368654b726eb/phase31) · [Launcher](shared-host.sh) · [Verify](verify-phase31.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Compact-idle passed 90/90 timing checks across three runs. All 418 baseline outcomes, 73 native tests and five browser scenarios passed. Strict qualification across all configurations failed with 21 reviews. Network #6 remains open. The preset is opt-in for deferrable writers and leaves station settings unchanged.

**Phase 30 ACK mutex contention and shared-host status**

[Findings](PHASE30.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/3d6efe6179d4d9b52dd5d6d3fa077c7b74b45bbf/phase30) · [CPU placement](shared-host.sh) · [Verify](verify-phase30.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Split CPU placement passed 12/12 status and 36/36 delivery checks. ACK core lock acquisitions fell from six to one per simulated frame. All 418 baseline outcomes and five simulated browser cases passed. Strict qualification failed with nine reviews across idle scheduling and two-CPU compact placement. Network #6 remains open. Station promotion and bench T0 remain pending.

**Phase 29 dispatch and callback timing**

[Phase 29 findings](PHASE29.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/dfd7b10eeb346396c026835348e356bc2d054c2a/phase29) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50420141742) · [Verify](verify-phase29.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Strict timing passed this run. All 418 baseline outcomes, five browser scenarios and 108 delivery p95 checks passed. Across 7,200 handoffs the probe identified time spent in sender commits and acquiring the core lock during ACK callbacks. Shared CPU controls missed 11 of 12 status p95 checks. Network #6 remains open and product pins are unchanged.

**Phase 28 delivery timing**

[Phase 28 findings](PHASE28.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/9ba1e727ba93b872a640b9ba86ef4ff875a1948a/phase28) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50416903942) · [Verify](verify-phase28.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

The audit now follows enqueue, receiver and ACK commits for the same message. WAL sync accounted for at least half the elapsed time in eight of nine priority O diagnostic ACK observations above 100 ms. All 418 baseline outcomes and five simulated browser scenarios passed. Five hosted delivery timing reviews keep strict qualification open. Product pins remain at Phase 26.

**Phase 27 startup and durable commit timing**

[Phase 27 findings](PHASE27.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/bc31ab5eb8741a199b3a6c86602fcae3519f9ff3/phase27) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50411879190) · [Verify](verify-phase27.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Replay status p95 returned to 0.524 ms. Shared CPU scheduling delayed fresh requests, while some slow WAL syncs showed very little scheduler wait. All 418 baseline outcomes and five browser scenarios passed. Eight timing reviews keep strict qualification open. Product revisions remain at Phase 26.

**Phase 26 receiver wakeups and enqueue**

[Phase 26 findings](PHASE26.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/b84102d93eccce2527407434c60e403e26e7786f/phase26) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50409835124) · [Verify](verify-phase26.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Receivers now wake by message ID and inbox setup runs at database startup. Local batch enqueue p95 peaked at 9.128 ms, down from 10.639 ms. Split and batch passed all 72 delivery checks. All 418 baseline outcomes and five browser scenarios passed. Strict timing remains open for replay status p95. Shared controls also recorded timing misses.

**Phase 25 polling latency**

[Phase 25 findings](PHASE25.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/944d38888b89ed3dcfd4e4f1ba94b0160e87ae76/phase25) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50405064177) · [Verify](verify-phase25.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Across 8,480 simulated polls, 46 took at least 10 ms. Receiver arrival waits led 22, SQLite led 16, mutex acquisition led seven and reply construction led one. All 418 baseline outcomes and five browser scenarios passed. One enqueue timing exception keeps strict qualification open. Phase 24 application and network pins remain unchanged.

**Phase 24 ACK observation and status**

[Phase 24 findings](PHASE24.md) · [Evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/17037595a6afdf7caf2a55b006622a150d420295/phase24) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50402803041) · [Verify](verify-phase24.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Fresh status passed 12/12 p95 checks with separate CPUs, 11/12 with lower-priority writers and 4/12 with ordinary sharing. All 418 baseline outcomes and five simulated browser scenarios passed. Strict timing remains open with one status miss and 15 delivery misses. Build Apps and Network together.

**Phase 23 CPU placement**

[Phase 23 results](PHASE23.md) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50399081828) · [Verify](verify-phase23.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Moving competing writers off the application CPUs improved fresh-status p95 passes from 0/12 to 9/12. The optional Linux launcher leaves existing services untouched. Eight timing reviews remain across baseline replay and split placement.

**Phase 22 ACK scheduling and status**

[Phase 22 report](PHASE22.md) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50396176669) · [Verify](verify-phase22.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

All 36 delivery checks passed with competing writes. Reuse a single connection for repeated status reads with `appliance-cli status --count 10`. Seven fresh-status p95 checks missed their limits. The station harness is ready for bench review. Live deployment remains pending.

**Phase 21 bounded API workers**

[Phase 21 results](PHASE21.md) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50391118997) · [Verify release](verify-phase21.sh) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/4357300cc073186880d064c7c202091aa62af3ae/phase21) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6)

Deploy Apps and Network together. The line API reuses workers with a new authorization context for every socket. Instant loopback can wake a pending lookup on commit. The measured polling and lock counts fell. Shared-host timing remains under review.

**Phase 20 request timing**

[Phase 20 findings](PHASE20.md) · [Trace data and methods](https://github.com/Alex-Pennington/mARScom-audit/tree/25bf15b2d5574f14b8afd90d9ba7246296006b08/phase20) · [Verify release](verify-phase20.sh) · [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Ranked issues](PRIORITIES.md)

The Phase 19 release matched 418 baseline outcomes and passed all five simulated browser cases. Concurrent storage tests passed 20/36 timing checks. The new diagnostic build separates API handoff, core lock acquisition, SQLite and scheduling delays. Status measurements use a separate connection comparison. Strict timing qualification remains open.

**Phase 19 shared-host timing**

[Phase 19 results](PHASE19.md) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50385411457) · [Verify release](verify-phase19.sh) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/f16943fd9ac9f2bd5c0fde997810fb22ffde113b/phase19) · [Ranked issues](PRIORITIES.md)

Instant loopback now commits each dispatch attempt and its event together. Phase 19 passed 36/36 initial storage checks and 18/18 hosted checks. A final local comparison with a writer sharing a CPU passed 17/18. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) remains open for intermittent host delays. Strict timing review remains outstanding.

**Phase 18 inbox timing**

[Phase 18 results](PHASE18.md) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50375651697) · [Verify release](verify-phase18.sh) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/eafb3301dbbd1392b645499cf28186c3e61a6bcf/phase18) · [Ranked issues](PRIORITIES.md)

**[Independent two-disk verification](PHASE18.md#independent-two-disk-verification) passed 54/54 checks**, up from 53/54. Trials 16–22 accounted for 5 of the 36 slowest inbox observations selected across batches, down from 35.

Deploy Apps and Network together. The BBS now commits passive message IDs with the scan position. Commands, replies and routing still require a durable claim before acting. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) remains open for shared-host timing failures.

**Phase 17 SQLite WAL timing**

[Phase 17 results](PHASE17.md) · [Verify release](verify-phase17.sh) · [Storage handoff](STORAGE-RUNNER.md) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/009691c41238fdc28890c95feb24c4ddc63fcf6f/phase17) · [Ranked issues](PRIORITIES.md)

The two-disk comparison passed 53/54 timing checks. Both writer placements passed all 18. The CPU-only inbox miss keeps [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) open. [Hardware validation](https://github.com/Alex-Pennington/mARScom-station/issues/34) stays with the bench agent.

**Phase 16 shared-host timing**

[Phase 16 results](PHASE16.md) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50366632254) · [Verify release](verify-phase16.sh) · [Shared-host check](shared-check.sh) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/740f0e2f7c6f01363c0ca947a9e505126c45dd2d/phase16) · [Ranked issues](PRIORITIES.md)

The hosted comparison passed all 18 ACP127-O checks with a competing CPU and disk writer. The new build made 13.7% fewer sync calls. Heavy simultaneous compilation and simulation still caused delays. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) tracks those spikes. Use the shared-host check to schedule timing runs around large jobs.

Deploy the pinned Apps and Network revisions together. The [bench agent](https://github.com/Alex-Pennington/mARScom-station/issues/34) owns physical validation.

**Phase 15 loopback timing**

[Phase 15 results](PHASE15.md) · [Dedicated runner](https://github.com/Alex-Pennington/mARScom/actions/runs/50363604175) · [Verify release](verify-phase15.sh) · [Performance evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/19410fc8124589713e7b5d52645d114204e6a607/phase15) · [Ranked issues](PRIORITIES.md)

All six batches met the three original ACP127-O p95 limits on a dedicated VM. The worst enqueue, inbox and frame ACK times at p95 were 1.65, 5.22 and 5.88 ms. All three timings still required review on the shared host, including after simulation stopped. Keep timing gates on an isolated runner and deploy the pinned Apps and Network revisions together.

All 73 native tests and five simulated end-to-end cases passed. The [bench agent](https://github.com/Alex-Pennington/mARScom-station/issues/34) owns physical validation.

**Phase 14 safety and authorization**

[Seven P0 findings](PHASE14.md) · [Verify release](verify-phase14.sh) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/99c07c76af85b9c8e57ab31f359c6f8d1111f798/phase14) · [Ranked backlog](PRIORITIES.md)

Transport receipts now expire with their service grant. Orderwires keep their selected service. The Station changes protect decoder output and preserve the originating service in radio-head logs. Protected member provisioning requires a checked card and a private plan. Follow the [first-pack procedure](https://github.com/Alex-Pennington/mARScom-apps/blob/46df89421c03d00e4f8dbac5054fd4b6bc66d091/appliance/docs/crypto.md#first-mars-startup-pack) before deploying the new Apps and Network revisions together.

All 73 native tests and five simulated end-to-end cases passed. Phase 15 investigated the three timing reviews in [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6). [Physical validation](https://github.com/Alex-Pennington/mARScom-station/issues/34) remains with the bench agent.

[Phase 13 results](PHASE13.md) · [Verify release](verify-phase13.sh) · [First seven checks](PRIORITIES.md) · [Ranked backlog](inventory/priorities.csv) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/blob/d812886a3f8e90cdd1eccf01801ec9a9c234107c/phase13/README.md)

The revised instant loopback passed the 20.82 ms O inbox p95 limit in six isolated batches and two network replays. All 93 inherited issues have a child-repository priority label, a rank and a rationale. The [bench handoff](https://github.com/Alex-Pennington/mARScom-station/issues/34) remains separate.

[Phase 12 results](PHASE12.md) · [Verify release](verify-phase12.sh) · [93 inherited issues](inventory/parent-issues.csv) · [Isolated timing](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/README.md) · [Bench agent handoff](https://github.com/Alex-Pennington/mARScom-station/issues/34)

All three timing medians passed on both hosted VMs. All 73 native tests and five simulated end-to-end cases passed. Physical acceptance is pending. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) was investigated in Phase 13.

[Phase 11 findings](PHASE11.md) · [Run verification](verify-phase11.sh) · [92 timing comparisons](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/report/reviews.csv) · [410 inventory entries](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/report/inventory.csv) · [Controller results](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/evidence/final/browser.json)

**83 timing flags cleared, six varied and three reproduced.** C6400VL, C8000VS and the audio levels test remain above their review limits. All 60 coverage gaps have documented outcomes, including 52 timed probes. The revised loopback host and deployment maps passed the native, simulated controller and contract checks.

[Phase 10 results](PHASE10.md) · [Run verification](verify-phase10.sh) · [Timing decisions](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/measurements.csv) · [Layer totals](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/layers.csv) · [Coverage gaps](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/coverage.csv)

All 725 baseline observations matched. The final native suites and simulated end-to-end tests passed. The initial audit recorded 92 timing reviews, nine comparisons below timer resolution and zero hard timing failures. The coverage report distinguishes related probes from unmeasured modules and directional paths.

[Phase 9 results](PHASE9.md) · [Verify the stack](verify-phase9.sh) · [Network](https://github.com/Alex-Pennington/mARScom-network/tree/666586fe42e57ff54a366a5343c86ec6de0ab712) · [Apps](https://github.com/Alex-Pennington/mARScom-apps/tree/2c3132bf495842ddd3faa3c7066713915745e20a) · [Audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/1e909c04d5bf4497d5e2edc2e2158ef6d44dfd14/phase9)

Zero-airtime practice stations now wake the scheduler when messages and ACKs are ready. Across two runs, inbox medians were **7.7–10.5 ms** across all four precedences, below the Phase 1 range of 60.8–63.9 ms. Both runs matched all 418 expected outcomes. The native tests, contracts and simulated controller suite passed. Radio and rate-limited link timing is unchanged.

[Phase 8 results](PHASE8.md) · [Verify Phase 8](verify-phase8.sh) · [Controller evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8/results) · [Timing comparison](https://github.com/Alex-Pennington/mARScom-audit/blob/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8/replay/comparison.csv)

Two browser operators exchanged messages and receipts through simulated 110A audio. A third station received a forwarded message. All seven protected operations left open in Phase 7 passed with the controller, and a missing controller still blocked sending. All 73 native checks passed. Both network replays matched all 418 Phase 1 outcomes. Phase 9 addresses the loopback delay observed here.

[Phase 7 results](PHASE7.md) · [Verify Web](verify-phase7.sh) · [Web source](https://github.com/Alex-Pennington/mARScom-web/tree/23cd9e0dd1f41e620827d933984db76621ea59cd) · [Browser timings](https://github.com/Alex-Pennington/mARScom-web/blob/23cd9e0dd1f41e620827d933984db76621ea59cd/verification/browser-times.csv)

Web now owns the operator interface, browser client, generated bindings and browser suites. All six production files matched the Phase 6 build byte for byte. The two-station walk passed in both directions using line API sends. The seven protected flows that required a controller are covered in Phase 8.

[Phase 6 results](PHASE6.md) · [Verify the appliance](verify-phase6.sh) · [Apps source](https://github.com/Alex-Pennington/mARScom-apps/tree/421b3b262cc6340e469294d2eb60db34161f29f6) · [Timing comparison](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/results/comparison.csv)

Apps, Network and Contracts now build the appliance from the child repositories. Apps owns sessions, ACP messaging, file transfers, BBS, forms, voice payloads, storage and the API host. All 73 native checks passed and 418 replay outcomes matched Phase 1. Loopback tail latency varied in Phase 6. Two voice tests require an external MELPe library.

[Phase 5 results](PHASE5.md) · [Verify the network](verify-phase5.sh) · [Network source](https://github.com/Alex-Pennington/mARScom-network/tree/730857ecd998bf0bbda4864ed631f9a1e559637b) · [Timing comparison](https://github.com/Alex-Pennington/mARScom-network/blob/730857ecd998bf0bbda4864ed631f9a1e559637b/verification/results/comparison.csv)

Network supplies route selection, net control, queues, retries, delivery policy and both SIS clients. The standalone library builds independently. The Phase 6 Apps host runs dispatch and receipt workflows with a single database owner. Both replays matched all 418 baseline outcomes. Loopback inbox timing varied in Phase 5.

[Phase 4 results](PHASE4.md) · [Verify the station](verify-phase4.sh) · [Station source](https://github.com/Alex-Pennington/mARScom-station/tree/ab233348b419a9954728949ba1c287df97cfa933)

Station owns radio control, scanning, scheduling, capture and keying interlocks. The release passed offline replay and simulated hardware checks with one CAT timing case requiring a rerun. Live hardware remains unverified.

[Phase 3 release](PHASE3.md) · [Verify the release](verify-phase3.sh) · [Performance comparison](https://github.com/Alex-Pennington/mARScom-audit/blob/866fc71b1bbe9be2492261bf0d712834c1f22abe/phase3/comparison.csv)

The [modem](https://github.com/Alex-Pennington/mARScom-modem/tree/7af038701620950b579d2b71e99e17654d2c4c6d) and [link](https://github.com/Alex-Pennington/mARScom-link/tree/c4c69c2120fc21d30ba5d6a089dfb80958f46666) projects build from their own source. The link project uses the modem's DSP and Appendix A headers.

[Phase 2 release and revisions](PHASE2.md) · [Verify the assembled pair](verify-phase2.sh) · [Interface profiles](https://github.com/Alex-Pennington/mARScom-contracts/blob/498c5256d43d988aa976c94b81f7e1b0a1f2ba42/v1/interfaces.json)

The mARScom child repos own the reconciled API, 47 guide pages, web fixtures and dependency checks. Greybeard and Phoenix are read-only source inputs.

The [Phase 1 report](PHASE1.md) records measured results for Greybeard, Phoenix and their direct SIS link. The [Phase 0 inventory](#find-the-evidence) maps source, modes and test coverage. Both original source trees remain authoritative during measurement.

| Published reference | Scope |
|---|---|
| [Phase 1 measurement contracts](https://github.com/Alex-Pennington/mARScom-contracts/tree/effe483367bea0bcb7e43208eca92d50540f915d) | Timing endpoints, delivery vocabulary and proposed usage shape |
| [Performance results](https://github.com/Alex-Pennington/mARScom-audit/tree/d4773f981cb9cbda72a91287ea0699f128a37e71) | Repeatable offline runner, manifests, raw observations and controls |
| [Mode and scenario summary](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/baseline/summary.csv) | Success counts, failures and latency by profile |
| [Remaining audit work](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/status.md) | Disposition of the 19 Phase 0 findings |

## Child repositories

| Repository | Layer | Responsibility |
|---|---|---|
| [mARScom-contracts](https://github.com/Alex-Pennington/mARScom-contracts) | Shared | Interface schemas and conformance vectors |
| [mARScom-audit](https://github.com/Alex-Pennington/mARScom-audit) | Cross-layer | Benchmark runners, metrics and regression evidence |
| [mARScom-modem](https://github.com/Alex-Pennington/mARScom-modem) | L1A–L1B | Signal processing and modem waveforms |
| [mARScom-link](https://github.com/Alex-Pennington/mARScom-link) | L1B, L2B–L2C | ALE, link quality and STANAG 5066 |
| [mARScom-station](https://github.com/Alex-Pennington/mARScom-station) | L0, L2A | Radio hardware, scheduling, scanning, station control and safety interlocks |
| [mARScom-network](https://github.com/Alex-Pennington/mARScom-network) | L3–L4 | Routing, network control, queues, retries, delivery and SIS clients |
| [mARScom-apps](https://github.com/Alex-Pennington/mARScom-apps) | L5–L7 | Sessions, ACP, file transfers, BBS, forms, voice, storage and API host |
| [mARScom-web](https://github.com/Alex-Pennington/mARScom-web) | UI | Kiosk, terminal overlay, browser client, generated bindings and tests · [Phase 7](PHASE7.md) |
| [mARScom-agents](https://github.com/Alex-Pennington/mARScom-agents) | Agents | Instructions, roles and tools of the AI agents that work on these repositories. No product code, and not part of a release pin |
| [mARScom-ask](https://github.com/Alex-Pennington/mARScom-ask) | User | Ask, the AI help window on the station screen. The user installs it with his own Claude Code or Codex. Not part of the suite installer or a release pin |

## Historical source inputs

| ID | Repository | Branch | Pinned source | Tracked paths |
|---|---|---|---|---:|
| G | greybeard-ale-public | main | [9e790b61](https://github.com/Alex-Pennington/greybeard-ale-public/tree/9e790b613d5d88330b50681082e6b70f83ca57d8) | 2,733 |
| P | phoenix_nest_mars | feat/appliance-core | [f1e2d402](https://github.com/Alex-Pennington/phoenix_nest_mars/tree/f1e2d4024907cf46389875acc77d6846b5e70cc2) | 630 |

Greybeard is a public snapshot. Phoenix directs appliance work to this feature branch. These revisions passed the direct SIS pilot. The API and guide differences at these pins are resolved in the Phase 2 build. This pair has no full appliance certification.

## Find the evidence

The following tables preserve the Phase 0 snapshot. The historical baseline table predates the Phase 1 measurements.

| Question | Index | Scope |
|---|---|---|
| What belongs to this layer? | [Group definitions](inventory/groups.csv) · [Module groups](inventory/modules.csv) | Proposed boundaries, file lists and audit questions |
| Where is an implementation? | [All files](inventory/files.csv) · [Build targets](inventory/build-targets.csv) | Every tracked path and 229 configured executable or library targets across five build trees |
| Which modes exist? | [Mode and direction](inventory/modes.csv) · [Additional profiles](inventory/profiles.csv) | 121 labels, 256 results and 36 policy or capability descriptions |
| How do components communicate? | [41 interfaces](inventory/interfaces.csv) · [55 lower-level operations](inventory/operations.csv) | Protocols, controller commands, SIS primitives, scanner commands and evidence links |
| What does the operator API expose? | [186 commands](inventory/api.csv) · [Guide comparison](inventory/guide-parity.csv) | Read or change, conditional writes, reply shapes, source mentions and parity |
| Which tests exist? | [Test files and supporting tools](inventory/test-files.csv) · [Case markers](inventory/cases.csv) | Test source, fixtures in code, runners and individual Python or web declarations where detectable |
| What selects a test? | [Harness](inventory/harness.csv) · [CTest](inventory/ctest.csv) | 100 targets, 18 component groups, five systems and 300 build-specific registrations |
| What has actually been measured? | [Historical rows](inventory/baseline.csv) · [Audit findings](AUDIT.md) | 79 recorded regression rows, historical station results and existing measurement tools |
| What would close the gaps? | [19 prioritized audit items](inventory/audit-gaps.csv) · [Method](METHOD.md) | Evidence, unanswered questions and acceptance criteria |

Use a group such as **ARQ** across the tables. Start at the interface, look up the implementation and existing test, then read the corresponding audit items. File and case tables link to pinned source. Download the larger CSVs locally for filtering if GitHub truncates the preview.

## Logical stack

| Layer | Scope | First places to inspect |
|---|---|---|
| L0 | Hardware, clock, CAT, PTT, tuner and radio head | G radio_drivers, gale_key, ldg_tuner, P stations/draws-pi |
| L1A | DSP, clock alignment, capture and engine stream | G channelizer, engine_proto, ale_engine, data_capture |
| L1B | ALE burst codecs, 110A, Appendix C and D | G openALE, ale3g tools, m110-modem, m110b-appc |
| L2A | Radio claims, scan, schedule and safety | G gale_rx, scan_driver, ale_scan |
| L2B | Link establishment and LQA | G ale_link, ale_ctl, ale_rlsu, lqa_db |
| L2C | CAS, DTS, ARQ, non-ARQ and SIS server | G s5066_node, arq_ctl, sis |
| L3 | HF networking controller, route and service choice | P route, services, ops, s5066_client |
| L4 | Queue, precedence, retry, receipt and parts | P core, store, frame, parts |
| L5 | Net and conversation lifecycle | P ops, api_ops, core. Logical responsibility spans modules |
| L6 | ACP formats, security and voice transforms | P acp126, acp127, acp201, cipher_slot, G voice adapters |
| L7 | Messaging, chat, files, BBS, forms and reporting | P compose, received, filemsg, bbs, forms, ops |
| UI and management | Kiosk, API, configuration, deployment and telemetry | G gale-web and health tools, P web_server, API handlers and settings |

These engineering labels follow the existing networking-controller and link-controller split. Some files implement several responsibilities. The [boundary decisions](REPOSITORIES.md) take precedence over a path's primary label when planning a move.
