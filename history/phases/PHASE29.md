# Phase 29 · Sender dispatch, loopback modem and receive callbacks

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Raw evidence and reproduction](https://github.com/Alex-Pennington/mARScom-audit/tree/dfd7b10eeb346396c026835348e356bc2d054c2a/phase29) · [Individual handoffs](https://github.com/Alex-Pennington/mARScom-audit/blob/dfd7b10eeb346396c026835348e356bc2d054c2a/phase29/evidence/handoffs.csv) · [Hosted workflow](https://github.com/Alex-Pennington/mARScom/actions/runs/50420141742) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**Strict timing passed this run. Network #6 remains open.** All 108 delivery p95 checks passed. Shared CPU controls still missed 11 of 12 status p95 checks. Among longer ACK handoffs, waiting for the core lock during earlier callback chunks was more prominent than waiting in the modem queue. The Phase 28 extreme delay did not recur. Application code and SQLite durability were unchanged.

## What happens between commits

Phase 28 observed a 304.592 ms interval between the enqueue commit and the receiver's final lock attempt. The previous probe left this interval undivided. Phase 29 follows two paths for each message.

1. **Outbound message.** After admission, the sender signals its scheduler. A tick selects the message, renders the frame and durably records the send attempt. Only then can it submit bytes to the modem. The modem worker dequeues the frame and invokes the receiver in seven-byte chunks.
2. **Returning ACK.** After the incoming message and pending ACK commit, the receiver schedules an answer. The same modem path runs in reverse. There is no separate send-attempt commit on this leg. The sender records acceptance of the ACK after the final callback reaches its core lock.

The diagnostic follows 3,600 deliveries, 7,200 handoffs and 14,400 transactions. Each handoff ends just before the last callback acquires the destination core lock. The verifier checks the matching ID and timestamp, event order, nested waits and WAL coverage. Earlier callback lock delays are inside callback time. The final lock and transaction have their own counters.

## Diagnostic results

Each row covers 600 handoffs of the indicated type across all four priorities. Timings are p95 milliseconds, ranked independently. Wake includes scheduler notification through the first tick holding the core lock. Select covers that tick through message selection. Attempt is the sender's SQLite COMMIT. Modem is queue insertion to dequeue. Callbacks include previous chunks up to the final lock attempt. Wait sums runnable delays sampled across the handoff. Wait overlaps wall time. The 10 ms cutoff is descriptive.

| Host and policy | Leg | Total | Wake | Select | Attempt | Modem | Callbacks | Wait | ≥10 ms |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Hosted shared | frame_ack | 4.726 | 1.835 | 1.243 | 0.000 | 0.736 | 3.312 | 2.895 | 0 |
| Hosted shared | inbox | 4.909 | 0.957 | 0.806 | 1.798 | 0.919 | 1.657 | 3.055 | 0 |
| Hosted split | frame_ack | 2.232 | 0.748 | 0.935 | 0.000 | 0.272 | 1.353 | 1.034 | 0 |
| Hosted split | inbox | 1.788 | 0.058 | 0.532 | 0.556 | 0.022 | 0.691 | 0.257 | 0 |
| Hosted batch | frame_ack | 5.115 | 1.833 | 1.531 | 0.000 | 0.625 | 3.426 | 3.330 | 0 |
| Hosted batch | inbox | 4.858 | 1.028 | 0.703 | 1.829 | 0.919 | 1.521 | 3.056 | 0 |
| Local shared | frame_ack | 7.306 | 4.420 | 0.974 | 0.000 | 1.029 | 3.986 | 4.382 | 5 |
| Local shared | inbox | 6.846 | 2.589 | 0.590 | 4.005 | 0.059 | 0.547 | 4.142 | 6 |
| Local split | frame_ack | 3.631 | 0.784 | 0.680 | 0.000 | 0.397 | 2.393 | 1.294 | 1 |
| Local split | inbox | 3.099 | 0.229 | 0.633 | 1.559 | 0.059 | 0.511 | 0.341 | 1 |
| Local batch | frame_ack | 4.055 | 2.153 | 1.113 | 0.000 | 0.736 | 2.139 | 2.689 | 2 |
| Local batch | inbox | 5.228 | 0.947 | 0.552 | 2.174 | 0.035 | 0.539 | 0.845 | 3 |

Ten outbound and eight ACK handoffs reached 10 ms, all local. The send-attempt commit was the longest interval in four of the ten outbound cases. Callbacks led six of the eight ACK cases. The modem queue led none of these 18 cases.

Since the hosted runner had no handoffs over 10 ms, we also examined the 30 longest in each group, giving equal weight to both hosts and all three policies. Among those 180 outbound handoffs, the attempt commit led 86 and scheduler wake led 40. Among 180 ACK handoffs, callbacks led 124. Earlier chunk lock acquisition consumed at least half the entire ACK handoff in 103 cases. Queue residence led just three outbound and two ACK cases. This additional comparison is exploratory.

* **Local shared, priority R, batch 1, trial 21.** The longest outbound handoff took 19.131 ms. Selection to commit start took 12.849 ms. The dispatch thread recorded 11.971 ms of runnable delay across its wider dispatch interval.
* **Hosted batch, priority P, batch 1, trial 15.** The 8.903 ms outbound handoff included a 6.489 ms send-attempt WAL sync with 6.219 ms of runnable wait. The intervals overlap.
* **Local shared, priority O, batch 2, trial 25.** The 16.853 ms ACK handoff included 11.712 ms in callbacks. Earlier core lock acquisition accounted for 11.546 ms. Queue residence was 0.122 ms. This identifies where the thread waited but does not establish which operation held the lock.

The next useful trace is the identity and duration of the core lock holder during each ACK chunk. Keep the current release settings while repeating the comparison across more host windows.

## Priority O exceptions

Five of 900 diagnostic inbox observations exceeded 20.820 ms. Four ACK observations exceeded 27.851 ms. For each exception we subtracted the median of passing priority O peers in its own batch, then took the median difference. Excess inbox time was 15.213 ms, with 12.299 ms of additional outbound handoff time. Excess ACK time was 23.284 ms, with 5.773 ms of additional ACK handoff time. The latter milestone also includes earlier delivery stages. Median differences are not additive. These small samples describe this run only. See the [matched measurements](https://github.com/Alex-Pennington/mARScom-audit/blob/dfd7b10eeb346396c026835348e356bc2d054c2a/phase29/evidence/matched.json).

## Release qualification

Each host ran all six orderings of two writers on shared CPUs, on separate CPUs (split) and on the shared CPUs under lower-priority batch scheduling. The release ran first, followed by a separate instrumented process. Only the uninstrumented release entered qualification. Each batch tested 100 fresh status connections and 25 deliveries per priority. Delivery times below are the worst batch priority O p95 in milliseconds. Limits remain 1.946 for status, 9.309 for enqueue, 20.820 for inbox and 27.851 for ACK.

| Host and policy | Status p95 passes / 6 | Enqueue | Inbox | ACK | Delivery passes / 18 | CPU throttle events |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Hosted shared | 0 | 4.835 | 14.217 | 18.002 | 18 | 0 |
| Hosted split | 6 | 1.265 | 5.053 | 8.286 | 18 | 0 |
| Hosted batch | 6 | 4.379 | 13.028 | 18.870 | 18 | 0 |
| Local shared | 1 | 8.048 | 19.908 | 25.059 | 18 | 0 |
| Local split | 6 | 4.486 | 14.845 | 18.590 | 18 | 0 |
| Local batch | 6 | 4.192 | 10.305 | 16.742 | 18 | 0 |

Strict mode returned zero reviews for replay, split and batch. Split and batch passed all 72 delivery checks, 24 status median checks and 24 status p95 checks. Shared controls are reported separately. Shared status p95 peaked at 3.265 ms locally and 3.306 ms on the hosted runner. No CPU quota throttling was recorded.

The [four isolated release exceptions](https://github.com/Alex-Pennington/mARScom-audit/blob/dfd7b10eeb346396c026835348e356bc2d054c2a/phase29/evidence/release-exceptions.csv) all occurred on the local shared control. One ACK took 89.240 ms. With 25 messages per batch, the second largest observation sets p95, so a single slower observation can coexist with a passing gate. The previous five hosted delivery misses did not recur in this measurement window.

The probe adds logging, scheduler reads and synchronization. Its measurements can explain specific traced messages. They cannot identify the cause of an individual uninstrumented release miss, establish a hardware fault or reconstruct the original Phase 28 event.

## Verification and handoff

All 418 Phase 1 outcomes matched across 17 profiles. Replay p95 was 1.474 ms for fresh status, 2.802 ms for enqueue, 9.915 ms for inbox and 12.231 ms for ACK. Both standalone Network tests, 73 native tests and five Chromium scenarios passed. Browser coverage included protected-send refusal, bidirectional delivery, grant revocation, relay and protected traffic. Layer boundaries, API bindings, 47 guide pages, scanner, controller, SIS, service plans, worker, queue and rollback checks passed. The five new verifier tests cover identity, chronology, nested waits, interval accounting and group weighting.

The release still pairs [Apps df6e9ad](https://github.com/Alex-Pennington/mARScom-apps/commit/df6e9ad72dd582b82190f712194af9ceb88db048) and [Network 6556be4](https://github.com/Alex-Pennington/mARScom-network/commit/6556be41e62cd5f164dd2ad51f503a979278d738). The local application SHA-256 matches Phase 28. The new timing probe runs on disposable software pairs only. The [separate T0 bench report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7856650206) remains outside the five simulated scenarios. No station change or lab run was requested.

Run `bash verify-phase29.sh release29` with a new directory for archived verification. Set `PHASE29_STRICT=1` to reject timing reviews and `PHASE29_FULL=1` to rerun the software suite. The [handoff workflow](../../.github/workflows/handoff.yml) rebuilds both binaries and repeats live timing.
