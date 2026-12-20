# Pi modem workload · Combined candidate

[Machine-readable pin](pi-modem-short.json) · [Combined modem source](https://github.com/Alex-Pennington/mARScom-modem/tree/b3d937da9f2b02acfc925d122881d8ab3ecbcac1) · [Tyr handoff](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7887503210) · [Preflight evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/0731330862da158b2220508b320e1bc437c9556a/pi-short)

**Requested through Tyr. Cluster execution is unconfirmed.** The [workload reference](https://github.com/Alex-Pennington/greybeard-pi-cluster/tree/1cacc5746b5d059eff5aaec45d5d065781924315/workloads/mars-suite/modem-110-short) still names the old runner commit. The cluster owner needs to update the manifest, checkout, strict verifier and build provenance together. Use a fresh attempt directory for each task and rebuild all seven binaries from the combined commit. Reject dirty or mixed revisions.

The branch `integration/pi-110-short-50` in mARScom-modem combines the following sources without changing modem main or station pins.

| Input | Included work |
|---|---|
| `a7594169` | Streaming low-memory runner, table definitions and memory guard |
| `26c8ceb7` | Appendix C turbo equaliser with the round-five two-path channel fit |
| `c0cf6147` | Serial fade handling, shared chain checks and experimental MMSE receiver |

## Admission and scope

The request covers 274 tasks with data and channel seeds 1/1. There is one smoke test and 91 rows each for zero impairment, known-bad and shortened exploratory runs. These are offline checks with conformance set to false. Full-length lines remain separate. No RF or deployment is requested.

Start on one qualified ARM64 node with the smoke row, reference memory tasks and flagged controls. Keep the 512 MiB process-group guard, unused swap, one task per node, one CPU and local scratch. The largest local x86-64 peak was 449.4 MiB. At 1.5 times peak rounded up, allow at least **675 MiB available** for initial qualification. Check the ARM64 maximum before expanding.

## Negative controls

All six reference tasks passed the strict checker when supplied the combined commit. The seven row tests and 71 verifier tests also passed. The 183 historical records exercised the legacy-reference path only.

Two additional 110A 2400L known-bad tasks, 2 ms / 5 Hz and 5 ms / 1 Hz, delivered all 72,000 bits with zero errors at 20 dB. This is good receiver performance but invalidates these negative controls. The checker rejected both. Tyr was asked to [hold cluster-wide dispatch](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7887592142) for intake review. Check the corresponding B and D rows separately. Keep acceptance criteria and BER thresholds unchanged.

[Separate diagnostic evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/81fa62c5724cadb0a499d90e74efbf23610e947e/pi-short) shows 3,041 and 3 errors respectively when the impairment offset was increased from 10 to 20 dB. These results support a targeted review of the negative controls. Neither the submitted workload nor its verifier has been changed.
