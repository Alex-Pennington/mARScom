# Phase 12 · Timing isolation and bench handoff

[Dedicated VM runs](https://github.com/Alex-Pennington/mARScom/actions/runs/50350964752) · [Timing evidence and interpretation](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/README.md) · [Issue crosswalk](inventory/parent-issues.csv) · [Bench agent work order](https://github.com/Alex-Pennington/mARScom-station/issues/34) · [Verifier](verify-phase12.sh)

## Timing decision

All three [Phase 11](PHASE11.md) flags cleared on **both dedicated GitHub-hosted VMs**. Each job completed its builds before taking 15 serial measurements per case on one logical CPU after warm-up. No thresholds or production code changed.

| Workload | Limit, ms | [VM 1](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/evidence/vm1.json) median | [VM 2](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/evidence/vm2.json) median |
| --- | ---: | ---: | ---: |
| C6400VL decode | 1,124.57 | 750.09 | 929.14 |
| C8000VS decode | 117.42 | 78.64 | 96.95 |
| Audio levels API test | 26.00 | 18.40 | 21.10 |
| Audio scratch files in memory | Control | 5.43 | 7.55 |

The decoder results tracked CPU time. Both jobs used identical executables on different CPU models. The shared workspace used a different compiler. The data cannot attribute the earlier flags to one cause. Storage affects the audio fixture, which uses a fake controller. Moving scratch files into memory reduced its median on both VMs. Individual on-disk trials still reached 107.64 ms. Keep measuring the disk-backed workload.

## Verification and lab boundary

The verifier rechecks the 725 archived observations, layer boundaries, API and 47 guide pages. Fresh [network replay](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/evidence/replay/comparison.csv) matched all 418 outcomes across 17 profiles. Inbox medians were 11.01–12.00 ms. All five [end-to-end cases](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/evidence/runs/browser.json) passed with a simulated controller, covering missing-controller refusal, two-way receipt, EMCON revocation, relay and protected traffic.

All [73 native tests](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/evidence/native.csv) and four queue tests passed. No hard limit failed. Two p95 values triggered review. The Z frame ACK cleared on all three repeats. The O inbox exceeded 20.82 ms in two of three repeats and [remains under review](https://github.com/Alex-Pennington/mARScom-network/issues/6). [Repeat measurements](https://github.com/Alex-Pennington/mARScom-audit/blob/df8919364b29deac1e1e7d6a5e27c3b539100d51/phase12/evidence/tails.jsonl)

**Physical acceptance remains with the bench agent.** [Station's receive-only check](https://github.com/Alex-Pennington/mARScom-station/blob/1c6fcfb8f5847017d540939dd902510cf640ddd8/verification/HIL.md) restricts CAT to two read commands and evaluates a one-second 48 kHz capture. The simulator and negative checks passed. The hardware preflight refused the cloud workspace because the radio and capture device were absent. The bench agent should attach sanitized results to [Station #34](https://github.com/Alex-Pennington/mARScom-station/issues/34). Transmit and over-the-air validation remain outside this run.

## Open work inherited from both parents

The [crosswalk](inventory/parent-issues.csv) maps 76 Greybeard and 17 Phoenix open issues to a single primary owner each. Pull requests are excluded. Each child issue links to the original discussion and supplies a verification step. These are open reports to check against the extracted release. Source issues remain open and no comments, labels or assignments were moved. The new bench and latency issues are separate.

| Primary owner | Inherited | Scope |
| --- | ---: | --- |
| [Station](https://github.com/Alex-Pennington/mARScom-station/issues) | 33 | Deployment, radio control, scanning, capture and safety |
| [Modem](https://github.com/Alex-Pennington/mARScom-modem/issues) | 12 | Signal processing, waveform support and modem interfaces |
| [Apps](https://github.com/Alex-Pennington/mARScom-apps/issues) | 12 | Application behavior, voice, storage and packaging |
| [Web](https://github.com/Alex-Pennington/mARScom-web/issues) | 11 | Operator screens and browser workflows |
| [Audit](https://github.com/Alex-Pennington/mARScom-audit/issues) | 9 | Test coverage, fixtures and instrumentation |
| [Contracts](https://github.com/Alex-Pennington/mARScom-contracts/issues) | 6 | API behavior, shared profiles and conformance |
| [Link](https://github.com/Alex-Pennington/mARScom-link/issues) | 5 | ALE, LQA and SIS |
| [Network](https://github.com/Alex-Pennington/mARScom-network/issues) | 5 | Routing, addressing, queue policy and delivery |

## Recheck

Use `bash verify-phase12.sh /tmp/m12-check` with a new directory. For live issue reconciliation use `python3 check-issues.py --live` with authenticated GitHub CLI access. The [isolated timing workflow](../../.github/workflows/isolate.yml) can be rerun independently. The [weekly audit](../../.github/workflows/performance.yml) retains the full catalog. For the same full run locally set PHASE12_FULL=1 and GALE_CHROME to the browser executable. Real hardware is never opened by CI.
