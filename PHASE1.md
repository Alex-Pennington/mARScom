# Phase 1 · Offline reference measurements

**The two source revisions exchanged 6 of 6 synthetic ACP 127 messages over direct SIS.** Median time to verified inbox was 1.640 seconds, with a frame ACK observed at 2.539 seconds. The test used two Phoenix processes, two Greybeard nodes and the simulated half-duplex channel. No radio was keyed.

| Role | Pinned revision |
|---|---|
| Station and protocol source | [Greybeard 9e790b61](https://github.com/Alex-Pennington/greybeard-ale-public/tree/9e790b613d5d88330b50681082e6b70f83ca57d8) |
| Message source | [Phoenix f1e2d402](https://github.com/Alex-Pennington/phoenix_nest_mars/tree/f1e2d4024907cf46389875acc77d6846b5e70cc2) |
| Measurement definitions | [mARScom-contracts v1](https://github.com/Alex-Pennington/mARScom-contracts/tree/effe483367bea0bcb7e43208eca92d50540f915d) |
| Runner and results | [mARScom-audit reference run](https://github.com/Alex-Pennington/mARScom-audit/tree/d4773f981cb9cbda72a91287ea0699f128a37e71) |

## What to compare before moving code

| Boundary | Reference | Evidence |
|---|---|---|
| L1A channelizer | Median 220 ms for five seconds at 8 MS/s | [Samples](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/baseline/samples.jsonl) |
| L1B waveforms | 297 exact decodes across 99 profiles, including 24/24 D8 and D9 clean-input checks | [Per-mode timing](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/baseline/summary.csv) |
| 2G ALE reception | 462/480 words at −6 dB and 331/480 at −7 dB, matching the recorded T3 counts | [Sweep](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/baseline/ale.json) |
| L2C simulated 5066 | 1,490 bit/s clean and 1,173 bit/s with seeded loss on a 2,400 bit/s channel | [Transfer results](https://github.com/Alex-Pennington/mARScom-audit/tree/d4773f981cb9cbda72a91287ea0699f128a37e71#greybeard) |
| L2C link reuse | Median far indication 2,167 ms first ARQ and 837 ms repeated ARQ for 128 bytes | [Matched rounds](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/link-series/transfers.csv) |
| Phoenix application | 100/100 loopback messages verified, median 62.55 ms to inbox and 102.02 ms to frame ACK | [Results and percentiles](https://github.com/Alex-Pennington/mARScom-audit/tree/d4773f981cb9cbda72a91287ea0699f128a37e71#phoenix-and-integrated-path) |

The 725 observations include several timestamps for a single message. They are not 725 independent transmissions. Local completion, next-hop confirmation, inbox visibility, frame ACK and operator receipt remain separate evidence levels.

## Interpretation and next work

The [functional checks](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/checks.csv) recorded 23 passes and one skip for missing tshark. The full controller stand needs a user systemd manager. The direct link test bypassed it. The measured Phoenix status block conformed to the proposed usage schema. The web contract and guide copies still need reconciliation.

Use the [reproduction guide](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/REPRODUCE.md) for repeats. Keep the historical [station mode ledger](inventory/modes.csv) separate from clean file tests. Next, repeat the pilot on a controller-capable host, run impaired Appendix D fixtures and establish variation on representative hardware before adopting regression thresholds. The [audit follow-up](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/status.md) maps the remaining gaps.
