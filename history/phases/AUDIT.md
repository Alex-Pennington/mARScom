# Phase 0 findings

**First action** — establish a compatible source pair before collecting a release baseline. Keep the current pair as a reproducible record of the differences. The [audit register](inventory/audit-gaps.csv) assigns concrete checks to 19 findings. P0 items block interpretation of the pilot, P1 items isolate individual layers and P2 items cover monitoring cost and legacy scope.

## Checks performed

| Check | Result | Interpretation |
|---|---|---|
| Greybeard mode table validator | Pass, 256 rows | The table meets its own structural checks. This says nothing about a new run. |
| Web API check with Phoenix path | Exit 1 | Same 186 command names. Only the status command declaration differs. Phoenix describes usage as Object. The web copy defines Usage and UsageSource and checks nested counts. |
| Web guide check with Phoenix path | Exit 1 | 29 identical pages, three changed and 15 web-only. BBS-SETUP, MAIN and RESENDS differ. |
| CMake configuration and CTest listing | 5 build trees inventoried | 300 registrations. No binaries or benchmark suites were run. |

The API mismatch is a schema difference. The Phoenix implementation emits usage data and the web tests accept its absence. No runtime failure was demonstrated. Preserve the more precise definition and review the 15 extra guide pages before synchronizing. A blind copy from Phoenix could discard content. Of the 186 commands, 108 declare changes and 78 declare reads. Four read declarations can change state under specified inputs. Only 21 commands declare reply schemas. Measure changed and read-only invocations separately.

## What the mode ledger establishes

These are stored direction records across historical revisions. They do not form a controlled sample of independent transmissions. The table includes earlier seeded revision associations and later work in progress. The seven retained passes with newer WIP annotations include four failures and three link-quality outcomes. Keep both fields visible.

| Family | Pass | Link quality | Fail | Not run | Inapplicable |
|---|---:|---:|---:|---:|---:|
| 110A | 24 | 2 | 0 | 0 | 0 |
| Appendix C | 18 | 44 | 0 | 0 | 0 |
| Appendix D | 74 | 24 | 12 | 0 | 2 |
| ARQ profiles | 24 | 0 | 0 | 0 | 0 |
| ALE, AQC, follow-on, RLSU | 8 | 0 | 0 | 0 | 0 |
| Voice | 7 | 1 | 0 | 2 | 0 |
| **Directional total** | **155** | **71** | **12** | **2** | **2** |
| Self-decode, separate | 14 | 0 | 0 | 0 | 0 |

- **Appendix D** accounts for every stored FAIL. D8 failed A to B for L/M/S/U. D9 failed in both directions for all four. The [prior investigation](https://github.com/Alex-Pennington/greybeard-ale-public/blob/9e790b613d5d88330b50681082e6b70f83ca57d8/docs/analysis/110d-core-2026-12-14/REPORT.md) distinguishes clean decoding from radio-path limitations and receiver issues. It predates path changes. Retest against fixed inputs before attributing a defect. The deferred rules apply to matching LINK QUALITY rows only.
- **Appendix C** accounts for 44 of 71 LINK QUALITY records. Its imported calibration and held-out results provide a control. Keep signal conditions, false acceptance and exact-frame success separate.
- **Codec2 1200** accounts for both NOT RUN rows. It is an encoder profile outside the inspected service voice allowlist. Confirm intended eligibility before requesting station trials. The two wider Appendix D entries are marked inapplicable.
- **3G ALE** has offline burst tools and a separate fixed-channel RLSU endpoint with station checks in both directions. Those checks cannot establish full 3G capability.
- **75 bps** is covered by modem and interference tests. Record 4415 conditions explicitly. A 75L entry alone cannot identify which conformance test ran.

## Performance evidence already available

| Evidence in G or P | What it measures | Missing comparison |
|---|---|---|
| G tests/baseline.json and run_all.py | Words, false detections, burst scores, interop and functional rows | Original, remeasured and added rows have different provenance. Pin each new row to both builds and fixture revisions. |
| G tests/bench_channel.cpp and bench_gale_rx_cpu.py | Channel cost and decoder CPU seconds per audio second | Match CPU to queue lag and missing samples at the same load. |
| G measurements/health-2026-12-04 and health_sample.py | Minute CPU and memory samples with labeled activity | Minute samples cannot explain individual subsecond stalls. Add per-operation spans and collector overhead. |
| G tests/test_s5066_arq.py | Request to confirmation, throughput and repeated D_PDUs under deterministic loss, errors and fades | Time includes CAS setup. Report cold and held-link transfers separately. |
| G tests/m110d_channel.py and docs/harness.md | Short six-burst regression check and separate full measurement | Preserve the distinction between a smoke check and complete channel coverage. |
| G tools/m110_modem.py | Four explicit group filters select 45 of 65 modem registrations | The other 20 include IQ sweeps and long Appendix D cases. Identify alternate runners or planned exclusions before claiming routine coverage. |
| P tests/test_route_next.cpp, test_badday.cpp, test_receipt_back.cpp and test_sis_controller.cpp | Routing rules, failure handling, acknowledgements and SIS state | Separate route evaluation, queue wait, storage contention, local send, hop confirmation and end receipt. |
| G e2e, e2e-real and e2e-roundtrip | Operator workflows across several backends | Match UI action to API service time and final paint. Separate stub, real, simulated and station results. |

## Pilot for Phase 1

Use the same synthetic ACP 127 object, destination and precedence through instant loopback, a direct simulated 5066 pair, and a controller-backed pair. Record the path actually exercised. Only the last path can establish controller cost. Add a non-ARQ control and a lost-response case. No live station is required to begin.

1. Pin both binaries, backend, test fixture checksum, seed, configuration hash, CPU class and build flags. Assign a run, message, attempt and hop ID. Keep the mapping local, outside standard frames.
2. Timestamp enqueue, route checks, selection, claim, link readiness, SIS submit, local send, optional remote confirmation, durable receipt and optional QSL. Keep actor-specific monotonic times. Report cross-host uncertainty and avoid summing overlapping spans.
3. Reconcile submitted attempts with completed, refused, expired, pending and unknown outcomes. A late result updates its own attempt. A non-ARQ local completion is sent. A node or client confirmation covers its specified hop. A final receipt is a separate event. Use only receipt-eligible originals for receipt rates.
4. Report sample size, failures, skips, p50 and p95 by condition, with p99 only when supported by trial count. Measure goodput as unique verified payload bytes divided by elapsed seconds. Keep protocol repeats and application resends in separate counters.
5. Preserve raw evidence locally. Publish only sanitized summaries without message bodies, keys, station identifiers, dial values, raw logs or protected plans. Set budgets after replicated measurements establish variability.
