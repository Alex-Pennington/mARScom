# Phase 25 · Receiver and sender poll latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Measurements and method](https://github.com/Alex-Pennington/mARScom-audit/tree/944d38888b89ed3dcfd4e4f1ba94b0160e87ae76/phase25) · [Hosted run](https://github.com/Alex-Pennington/mARScom/actions/runs/50405064177) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

Of 4,040 receiver polls, 40 took at least 10 ms. Waiting for the message to arrive dominated 22, SQLite dominated 13, mutex acquisition dominated four and reply construction dominated one. Only six of 4,440 sender polls reached 10 ms. SQLite and mutex acquisition each led three.

**Prioritize the receiver wait and the work holding the core lock.** Trace notification, lock reacquisition and time spent by the lock owner before changing the wait deadline. Test initializing inbox tables once per database separately. Response formatting alone offers little evidence of a broad fix. The extreme Phase 24 sender stall did not recur, so its cause remains unconfirmed.

## How the polls work

Both sides call [get](https://github.com/Alex-Pennington/mARScom-apps/blob/1369ff22d60240e71734a3c610c48497d7dcfe98/appliance/src/api_server.cpp#L3008). The receiver may wait for a missing message. The sender checks an existing outbound message for ACK state. Both construct the message and [inbox details](https://github.com/Alex-Pennington/mARScom-apps/blob/1369ff22d60240e71734a3c610c48497d7dcfe98/appliance/src/api_inbox.cpp#L1866). Each successful lookup opens a second SQLite connection and checks three tables and one index. The client waits for inbox delivery before polling the sender. A committed ACK can remain unseen during either path.

A separate probe followed 3,600 deliveries across two hosts. It accounts for the handler from request dispatch through response construction. Release timings come from separate uninstrumented runs. Neither the API nor production scheduling, durability, polling cadence or timing limits changed.

## Handler p95 by side

Times are milliseconds across individual polls including retries. SQL covers open, schema checks, statement preparation, stepping, finalization and close. SQL off-CPU is an estimate within SQL time. It includes both scheduler delay and blocking. Mutex measures application lock acquisition. Arrival includes the receiver condition wait and its lock reacquisition. Reply covers message construction, inbox enrichment and serialization outside wrapped calls. Each column is ranked separately.

| Host and policy | Side | Polls | Handler | SQL | SQL off-CPU | Mutex | Arrival | Reply |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Local shared | receiver | 666 | 8.304 | 2.152 | 1.048 | 2.086 | 5.776 | 0.241 |
| Local shared | sender | 817 | 6.066 | 1.591 | 0.373 | 3.995 | 0.000 | 0.169 |
| Local split | receiver | 617 | 6.949 | 2.108 | 0.398 | 0.003 | 5.137 | 0.296 |
| Local split | sender | 669 | 3.282 | 1.679 | 0.230 | 1.663 | 0.000 | 0.205 |
| Local batch | receiver | 660 | 8.279 | 2.416 | 0.997 | 1.560 | 5.756 | 0.405 |
| Local batch | sender | 787 | 3.720 | 1.345 | 0.208 | 2.587 | 0.000 | 0.180 |
| Hosted shared | receiver | 772 | 6.401 | 0.775 | 0.250 | 2.736 | 5.559 | 0.149 |
| Hosted shared | sender | 742 | 3.524 | 0.590 | 0.120 | 2.869 | 0.000 | 0.103 |
| Hosted split | receiver | 600 | 2.385 | 1.266 | 0.354 | 0.288 | 1.330 | 0.210 |
| Hosted split | sender | 636 | 1.067 | 0.806 | 0.149 | 0.171 | 0.000 | 0.127 |
| Hosted batch | receiver | 725 | 6.402 | 0.845 | 0.321 | 3.355 | 5.236 | 0.147 |
| Hosted batch | sender | 789 | 4.056 | 0.540 | 0.049 | 3.101 | 0.000 | 0.103 |

## What dominated slow calls

Each poll taking at least 10 ms contributes once to its largest category. This cutoff is for diagnosis only. Other covers dispatch and message lookup outside the named stages. The last two columns describe the single slowest poll in each group, in milliseconds.

| Host and policy | Side | SQL | Mutex | Arrival | Reply | Other | Worst | Largest part |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | --- |
| Local shared | receiver | 8 | 1 | 6 | 1 | 0 | 49.808 | sqlite 46.442 |
| Local shared | sender | 2 | 0 | 0 | 0 | 0 | 13.165 | sqlite 5.973 |
| Local split | receiver | 1 | 0 | 4 | 0 | 0 | 14.233 | arrival 12.927 |
| Local split | sender | 1 | 2 | 0 | 0 | 0 | 15.339 | mutex 11.870 |
| Local batch | receiver | 3 | 1 | 10 | 0 | 0 | 33.918 | arrival 32.151 |
| Local batch | sender | 0 | 1 | 0 | 0 | 0 | 13.171 | mutex 6.102 |
| Hosted shared | receiver | 0 | 1 | 1 | 0 | 0 | 11.298 | mutex 6.783 |
| Hosted shared | sender | 0 | 0 | 0 | 0 | 0 | 8.090 | sqlite 7.974 |
| Hosted split | receiver | 0 | 0 | 0 | 0 | 0 | 3.216 | sqlite 1.610 |
| Hosted split | sender | 0 | 0 | 0 | 0 | 0 | 1.906 | sqlite 1.770 |
| Hosted batch | receiver | 1 | 1 | 1 | 0 | 0 | 14.715 | sqlite 9.016 |
| Hosted batch | sender | 0 | 0 | 0 | 0 | 0 | 8.361 | sqlite 8.247 |

The slowest local receiver poll was shared batch 4, ACP127-P trial 3. SQLite accounted for 46.442 of 49.808 ms, including 32.806 ms in statement stepping. SQLite used 8.031 ms of thread CPU. The worker also accumulated 40.002 ms of runnable wait around the request. These intervals overlap. A storage stall cannot be inferred from elapsed SQLite time alone.

The slowest sender poll occurred in local split batch 3, ACP127-O trial 3. Application mutex acquisition accounted for 11.870 of 15.339 ms. The handler began at 5.822 ms after send, the ACK committed at 17.654 ms and the handler returned at 21.161 ms. The lock time spans work before commit and cannot all be attributed to observation delay.

For the first complete reply on each side of a new pair, median schema-check time ranged from 2.790 to 5.370 ms across hosts and sides. Subsequent checks had pooled p95 values of 0.369–0.981 ms. Startup and recurring costs differ. Arrival spans include condition-variable lock reacquisition and scheduling. The maximum observed arrival span of 32.151 ms includes time beyond the nominal 2 ms wait.

## Release verification

Apps 1369ff2 and Network c97c77b remain paired. The local release binary matched the published Phase 24 SHA-256. GitHub rebuilt the pinned release independently. Each host ran all six orderings of three policies with two competing durable writers. Shared used ordinary scheduling on the application CPUs. Split moved writers to separate CPUs. Batch lowered writer priority on shared CPUs.

Each batch used 100 fresh status connections and 100 deliveries. The status p95 limit is 1.946 ms. Delivery checks score enqueue, inbox and frame ACK p95 for 25 ACP127-O messages per batch.

| Host and writer policy | Status p95 passes | Worst p95 (ms) | Delivery passes | CPU throttles |
| --- | ---: | ---: | ---: | ---: |
| Local shared | 2/6 | 4.034 | 17/18 | 0 |
| Local split | 6/6 | 1.036 | 18/18 | 0 |
| Local batch | 6/6 | 0.831 | 17/18 | 0 |
| Hosted shared | 4/6 | 2.420 | 18/18 | 0 |
| Hosted split | 6/6 | 0.233 | 18/18 | 0 |
| Hosted batch | 6/6 | 1.932 | 18/18 | 0 |

All 418 outcomes matched across 17 baseline profiles with no timing reviews. The layer, API, 47-page guide, controller, scanner and SIS contracts passed. Both standalone network tests, 73 native tests, queue, rollback, concurrent read, worker and status CLI checks passed. All five simulated browser scenarios passed, covering refusal, bidirectional exchange, kiosk authorization, relay and protected traffic.

**Strict qualification failed. Network #6 stays open.** Split and batch policies passed 24/24 fresh status p95 checks and 71/72 delivery checks. Local batch 5 missed enqueue p95 at 10.639 ms against 9.309 ms. This occurs before polling. The untreated shared control separately missed six status checks and one inbox check. The reduction from 16 strict reviews in Phase 24 to one here occurred with unchanged release code. It shows run-to-run variability.

Run `bash verify-phase25.sh release25` with a fresh directory. Set `PHASE25_STRICT=1` to reject timing reviews or `PHASE25_FULL=1` to rebuild and run software suites. The [handler workflow](../../.github/workflows/handlers.yml) runs calibration and a new crossover. Station acceptance remains with the bench lead through issue #1.
