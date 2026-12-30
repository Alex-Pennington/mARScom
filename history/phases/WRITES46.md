# Phase 46 follow-up · Durable writes and host timing

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Previous release](READS46.md) · [Fixed-response control](https://github.com/Alex-Pennington/mARScom-audit/tree/181e6049c4faa96f0f3b52c773f0797e51e4fe1b/phase46host) · [Candidate evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/181e6049c4faa96f0f3b52c773f0797e51e4fe1b/phase46writes) · [Hosted measurements](https://github.com/Alex-Pennington/mARScom/actions/runs/50543828094)

**Timing qualification failed. Keep Network #6 open.** Statement reuse reduced preparation time. The baseline replay passed, including O inbox. Local status spikes and storage-dependent delivery tails persisted. These software pins are for audit only. No change to the bench release.

## What changed

[Network bf680a6](https://github.com/Alex-Pennington/mARScom-network/commit/bf680a63ca1c7f000a8689b59bb75b1474f5c692) and [Apps 8a60696](https://github.com/Alex-Pennington/mARScom-apps/commit/8a606962a2cab4b7afe012457d631b4f7bead03c) reuse five statements per connection for insertion, state updates, sending, sent and event logging. A mutex protects binding through statement reset. Bindings are cleared on success and exception. A regression test forces a duplicate insert, checks rollback from another connection and reuses the statement with an embedded zero byte. The paired source copies match.

BEGIN IMMEDIATE, COMMIT and rollback behavior, WAL mode, synchronous=FULL on durable stores, message ordering and API responses are unchanged. No sleeps, writer pacing, thresholds or trial counts were adjusted.

## Can the client miss without application work?

A [separate experiment](https://github.com/Alex-Pennington/mARScom/actions/runs/50543324024) on the previous release kept both writers active after each batch. A small loopback responder returned a fixed synthetic status reply to the same two clients. Locally, 11 of 3,168 requests after the first call of each batch exceeded 1.946039 ms. The peak was 11.612 ms. Nine of the 11 occurred in windows with nonzero virtual CPU steal ticks. Neither hosted run had a subsequent miss. The archive includes first calls separately because they can include process startup.

The responder ran no application handler or database query. The control shows that a wall-clock miss is possible outside the service. It cannot identify which production requests were affected by host scheduling. Only the full application workload scores qualification.

## SQLite diagnostics

Local transaction measurements below are p95 in microseconds. The [previous and candidate samples](https://github.com/Alex-Pennington/mARScom-audit/blob/181e6049c4faa96f0f3b52c773f0797e51e4fe1b/phase46writes/evidence/transactions.json) are separate 3,200-message runs. The probe captures application calls to sqlite3_prepare_v2. A zero p95 means that at least 95% of sampled transactions made no timed prepare call.

| Stage | Prepare before | Prepare after | CPU before | CPU after | Elapsed before | Elapsed after |
|---|---:|---:|---:|---:|---:|---:|
| Enqueue | 112.52 | 0 | 758.11 | 704.30 | 2,804 | 2,800 |
| Attempt | 56.33 | 0 | 457.77 | 329.98 | 2,534 | 2,474 |
| Receiver | 75.84 | 16.57 | 509.67 | 405.45 | 2,500 | 2,328 |
| ACK | 78.75 | 0 | 467.61 | 343.58 | 3,034 | 2,886 |

The longest diagnostic ACK on the first hosted runner spent 649.261 of 649.344 ms inside WAL synchronization. The longest receiver transaction spent 428.609 of 428.720 ms there. On the repeat runner the longest ACK took 1.460 ms. These are diagnostic calls. They do not identify the cause of a specific release gate miss. Sync time includes any scheduling delays while inside the call.

## Uninstrumented release scores

Each row covers 192 checks and 3,200 status calls. The last two rows interleave both builds at every client position with fresh writers. Each retains the same eight control/direct/direct/control rotations.

| Run | Delivery misses | Status batch misses | Individual status misses |
|---|---:|---:|---:|
| Local candidate | 4 | 0 | 27 |
| Hosted candidate | 16 | 0 | 0 |
| Hosted repeat | 0 | 0 | 0 |
| Paired prior | 3 | 1 | 27 |
| Paired candidate | 1 | 4 | 46 |

The first hosted run missed eight frame ACK, seven inbox and one enqueue checks. The repeat passed all checks. In the paired run the candidate missed one inbox check. The direct client's status misses rose from 22 to 42 while original-client misses fell from five to four. The direct client's status path precedes message sending. The paired evidence does not establish that write reuse caused these spikes. All results were retained, including three local and one paired cgroup throttling events.

## Verification and next step

All 418 replay outcomes across 17 profiles matched, with no timing reviews. Native layer, API, 47 guide pages, controller, scanner and SIS checks passed. Three Network tests and 27 trace tests passed. The initial native run exhausted scratch space during four tests. After compressing old generated test binaries the full rerun passed 73/73. All five simulated browser cases passed. The bidirectional case made 339 API calls.

[Archive verification](verify-writes46.sh) checks the host control, matched source revisions, contracts, replay outcomes, transaction profiles and both paired builds. PHASE46_CANDIDATE=1 and PHASE46_STRICT=1 both fail on this evidence. Before promotion, repeat the same release and control on a dedicated software host with four available CPUs and durable local storage. Keep shared-host results visible. The [bench agent](https://github.com/Alex-Pennington/mARScom/issues/1) retains radio tests, e17 and T6.
