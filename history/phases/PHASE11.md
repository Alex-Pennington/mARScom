# Phase 11 · Audit coverage and timing investigation

[Timing decisions](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/report/reviews.csv) · [Inventory](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/report/inventory.csv) · [New measurements](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/report/coverage.csv) · [Method and limitations](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/README.md) · [Release verifier](verify-phase11.sh)

## What still needs attention

Of the 92 [Phase 10](PHASE10.md) flags, **83 cleared, six varied and three reproduced**. No hard loopback ceiling failed. The original limits remain in force.

| Reproduced comparison | Review above | First repeat | Five-trial median |
| --- | ---: | ---: | ---: |
| C6400VL decode | 1,124.57 ms | 1,170.29 ms | 1,387.22 ms |
| C8000VS decode | 117.42 ms | 129.55 ms | 140.54 ms |
| Audio levels test | 26.00 ms | 33.59 ms | 42.58 ms |

The two receivers decoded the expected payload with the same executable hashes as Phase 1. Ten alternating audio test pairs on one CPU had medians of 32.51 ms on the old host and 30.05 ms on the revised host. The cause remains open. Repeat on a dedicated machine before changing budgets. C6400M, C9600M, layer dependencies, received messages, templates and the first-leg message detail screen crossed the threshold in only one of their two measurements.

## Coverage

All 60 formerly empty entries now have a disposition. There are 16 module probes, 24 directional ARQ checks, six ALE and follow-on checks and six framed voice checks. Six groups refer to module measurements. Two 110D directions above 3 kHz fall outside this profile. The 410-entry inventory retains earlier indirect coverage labels.

The [nine zero readings](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/report/resolution.csv) were separate. Eight short tests now have high-resolution references. The second browser leg skips address book setup because the first leg already did it.

The tests ran offline. ARQ uses simulated bursts. MELPe transport used synthetic frames at 600, 1200 and 2400 bit/s. Audio codec performance, RF throughput and physical interlocks require separate validation.

## Release checks and fixes

* The verifier checked all 725 archived baseline observations and the cross-layer contracts, including the API and 47 guide pages. Fresh [network replay](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/evidence/replay/comparison.csv) matched all 418 outcomes across 17 profiles. Inbox medians ranged from 9.00 to 9.52 ms across precedences. ACP127-O frame ACK p95 fell from 29.21 to 21.18 ms against a 27.85 ms review limit.
* [Network](https://github.com/Alex-Pennington/mARScom-network/commit/99ed0f67565c9842548b8e2ef83d4d761e36bfd2) fixes a first-send race when a loopback ACK beats the completion callback. A deterministic test reproduced the failure on the old host. All 73 native tests, four queue checks and three consecutive direct browser round trips passed after the fix.
* [Station](https://github.com/Alex-Pennington/mARScom-station/commit/cb0b0577d1c8adf4ba69e96bdb49247ccff66fbb) adds the modem payload helper to both deployment maps. The isolated deployment suite passed 171 tests.
* All five [simulated controller cases](https://github.com/Alex-Pennington/mARScom-audit/blob/bf2b91905824753696b75c2dca1dc1ccdb3f57ce/phase11/evidence/final/browser.json) passed, including refusal without a controller, bidirectional messaging, EMCON revocation, relay and protected traffic.

## Run the audit

Run `bash verify-phase11.sh /tmp/m11-check` from this index with a new destination. Push and PR jobs regenerate the pinned evidence reports. The [weekly workflow](../../.github/workflows/performance.yml) builds the stack and collects fresh samples. For a local full run, use `GALE_CHROME=/usr/bin/chromium PHASE11_FULL=1 bash verify-phase11.sh /tmp/m11-live`. Add `PHASE11_STRICT=1` to fail on timing reviews. Inspect the base report and its extension together.
