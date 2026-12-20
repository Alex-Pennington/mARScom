# Pi modem workload · Combined candidate

[Machine-readable pin](pi-modem-short.json) · [Modem source](https://github.com/Alex-Pennington/mARScom-modem/tree/0b815b7f7cd5ca82fa38e40ed5570984657f7009) · [Workload](https://github.com/Alex-Pennington/greybeard-pi-cluster/tree/7787d3a2d6a05cc8308ddaf2b97316e606ffb06d/workloads/mars-suite/modem-110-short) · [Coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

## Replacement pin review

**Awaiting physical ARM64 qualification and dispatch confirmation.** [Tyr’s report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7890703201) and [cluster PR #1](https://github.com/Alex-Pennington/greybeard-pi-cluster/pull/1#issuecomment-7890703010) replace workload `cb703cf` with `7787d3a` for modem `0b815b7`. Tyr reported a QEMU smoke pass. Neither thread supplied physical board measurements, a staged bundle receipt or a job ID.

### Schema v2 review

The cluster validator returned 274 tasks and manifest SHA-256 `f6ebe87e5edebf4b359569e04abf91c85bb342c295e66c392b18a4a442e372ab`. Regeneration from the declared bundle and binary pins reproduced the manifest byte for byte. Both row files match the modem tables. All 274 unique identifiers, groups, seed pairs and short durations matched the requested plan.

All 7 row, 6 manifest and 86 checker tests passed, including 183 historical records. The 911-case matrix and CLI challenges had no disagreements. The v2 checker accepted the three saved native attempts with their correct commit and with an empty commit in bundle mode. It rejected a different commit and dirty source metadata in each case. For a bundle without Git metadata, require the staged ZIP and all seven binary hashes to match the [declared values](pi-modem-short.json). The ZIP was unavailable for independent verification.

The controller suite passed 18 of 27 tests directly. The other nine stopped at the 20 GiB free-space check in the development workspace. All 27 passed in a unit test with 25 GiB of free space simulated. Verify actual storage on the controller before dispatch. The reviewed PR revision has an empty workload registry. Cluster intake must confirm registration and staging.

### Earlier native evidence

[Independent verification](https://github.com/Alex-Pennington/mARScom-audit/tree/1941c11269cbbe3883248b4babe45756723c0b7b/pi-short/full-110-52) covered all 91 runnable rows. The checker accepted the 182 valid second- and third-step failures previously rejected and rejected the forged table SNR. The serial 2400L two-path control reproduced 0 errors at the first step and 3,041 at the second. BER limits remain unchanged. These x86-64 checks do not qualify ARM64.

Tyr coordinates one primary pass after cluster intake and single-node qualification. Retain fresh attempts and build receipts for all seven tools. Stop on mixed pins, failed controls or resource violations. If intake requires a new manifest revision, verify the new workload before dispatch. Report the actual revisions, job ID or blocker, node measurements and receipts in issue #1.

## Admission and scope

The request covers 274 tasks with data and channel seeds 1/1. There is one smoke test and 91 rows each for zero impairment, known-bad and shortened exploratory runs. These are offline checks with conformance set to false. Full-length lines remain separate. No RF or deployment is requested.

Qualify the reference memory tasks and flagged controls on one ARM64 node before expansion. Schema v2 requires the same smoke task on two distinct boards in sequential waves. Count it once among the 274 unique tasks. Keep the 512 MiB process-group guard, unused swap, one task per node, one CPU and local scratch. The earlier candidate’s largest x86-64 peak was 449.4 MiB. At 1.5 times peak rounded up, allow at least **675 MiB available** for initial qualification. Before expanding, require at least 1.5 times the measured ARM64 peak rounded up, while retaining the manifest minimum of 675 MiB. If the measured requirement is higher, enforce it before expanding.
