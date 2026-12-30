# Phase 10 · Automated performance audits

[Release verifier](verify-phase10.sh) · [Workflow](../../.github/workflows/performance.yml) · [Audit method](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/README.md) · [Raw trials](https://github.com/Alex-Pennington/mARScom-audit/tree/de4c280456a07ab40b55279e77beb894406227f1/phase10/evidence) · [Summary](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/summary.json)

## Release decision

The initial run met every hard limit. Of 312 timing comparisons, 211 passed, 92 warrant review and nine had a zero timer reading. Strict mode correctly rejected the run. A review is a signal to repeat a measurement under comparable conditions. The runs overlapped under a four-CPU quota.

| View | What to inspect |
| --- | --- |
| [Measurements](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/measurements.csv) | Filter by layer, group, scenario, mode and reference. Review rows show the measured value and limit in milliseconds. |
| [Layers](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/layers.csv) and [groups](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/groups.csv) | Find the checks that triggered a review. Counts are comparisons, including multiple baselines for the same operation. |
| [Quality](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/quality.csv) | Check ALE recognition, false words, link loss and retransmissions separately from latency. |
| [Coverage](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/report/coverage.csv) | Trace 48 groups, 70 module entries, 256 mode and direction entries and 36 policy profiles to related tests or a gap. |

The 92 reviews comprise 52 decoder medians, 35 native suite durations, four browser steps and one frame ACK tail. All 11 measured modem and link executables matched their Phase 1 hashes. The shared workload prevents attributing those slowdowns to a source change. The O-precedence ACK p95 was 29.2 ms against a Phase 9 reference of 21.5 ms. Inbox medians held at 7.7–9.0 ms. All inbox and frame ACK medians and tails stayed within the Phase 9 hard limits.

## Verification

* All 725 observations in 117 profiles matched Phase 1 outcomes, including 99 decoder modes. All four ALE sweeps matched. The 15 additional link transfers passed.
* Phase 2 contracts, API and guide checks, layer dependencies and SIS vectors passed. The 109 native entries passed across the final runs. The first station run shared a CPU with appliance tests and hit the scanner's 25-second wait limit. The entire ten-test station suite passed separately with the same timeout.
* All 44 RLSU cases, 51 simulated radio head cases, four queue checks, workflow fixtures, Codec2 probes and application probes passed.
* A direct two-way Chromium walk and [five controller-related cases](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/phase10/evidence/runs/browser.json) passed. They cover missing-controller refusal, two-way messages and receipts, emergency silence, routing through a third station, ALE and protected sends.

## Operating the audit

Pushes to main and pull requests check archived evidence against the pinned stack. The Sunday 04:17 UTC schedule requests a fresh build and live offline run. Manual dispatch offers full and strict options. Actions uses read-only repository access and retains reports and synthetic evidence for 14 days. It does not update pins or baselines. A child release must be selected in the index before it is covered by that release's audit.

Use a new short destination on Linux with the [Phase 9 tools](PHASE9.md#reproduce), CMake 3.21+, Node 24, Python 3.12, pyserial 3.5 and [audit dependencies](https://github.com/Alex-Pennington/mARScom-audit/blob/de4c280456a07ab40b55279e77beb894406227f1/requirements.txt). A live run also needs four available logical CPUs, the Codec2 command-line tools and local Chromium. Run on an idle host for timing decisions.

```bash
bash verify-phase10.sh /tmp/m10-check
GALE_CHROME=/usr/bin/chromium PHASE10_FULL=1 bash verify-phase10.sh /tmp/m10-run
```

Set `PHASE10_STRICT=1` with full mode to block on any review. The initial review threshold is 1.25 times the reference plus 1 ms. Missing evidence, functional drift, failed tests and the established loopback ceilings block ordinary runs. Inspect `archived/` for regenerated published decisions or `report/` for live decisions. Keep private browser traces and station workspaces local.

## Remaining gaps

Each layer has related timing evidence. Six groups lack dedicated timing comparisons — SIM, PROP, CP, MAP, OPS and AUDIT. SIM has loss counters. Sixteen module entries and 38 mode and direction entries lack mapped timings. Related group checks do not isolate every implementation. Local decoder and codec results cannot certify a directional path, physical RF, hardware timing or speech quality. The original repositories remain read-only fixture sources.
