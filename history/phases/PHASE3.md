# Phase 3 · Modem and link extraction

The two child projects now build directly from their own sources. The link project consumes the modem's DSP and Appendix A headers. The modem project has no dependency on link. Greybeard and Phoenix remain read-only fixtures for integration and comparison. Their source pins and the [Phase 2 release](PHASE2.md) are unchanged.

| Component | Tested revision | Scope |
|---|---|---|
| [mARScom-modem](https://github.com/Alex-Pennington/mARScom-modem/tree/7af038701620950b579d2b71e99e17654d2c4c6d) | 7af0387 | DSP, channelizer, 110A, 110B Appendix C, 110D, Appendix A LAN, receive and transmit helpers |
| [mARScom-link](https://github.com/Alex-Pennington/mARScom-link/tree/c4c69c2120fc21d30ba5d6a089dfb80958f46666) | c4c69c2 | 2G and 3G ALE, LQA, STANAG 5066 node, SIS, CAS, DTS, ARQ, rate control and simulated channel |
| [mARScom-contracts](https://github.com/Alex-Pennington/mARScom-contracts/tree/498c5256d43d988aa976c94b81f7e1b0a1f2ba42) | 498c525 | Phase 2 API, guide, layers, dispatch and SIS vectors |
| [mARScom-audit evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/866fc71b1bbe9be2492261bf0d712834c1f22abe/phase3) | 866fc71 | Phase 1 replay, individual samples and comparison |

The [assembly check](assemble-phase3.py) installs 1,025 implementation and test files from the two pinned children in a disposable Phase 2 pair. It rejects overlapping ownership and checks required native modules. The original implementations retain their paths and bytes except for the Appendix D helper split. Two payload helpers previously imported from the station controller are now local to the modem. The new payload test covers that boundary. The original station still supplies the scan and service policies, scheduling, hardware safety and keying. Phoenix retains the network client, persistence and receipt policy.

## Verification

All seven Phase 2 contract tests passed. The assembled pair passed the native dependency checks, API, 47 guide pages, controller, scanner and eleven SIS vectors. All 26 selected CTest entries passed across DSP, waveforms and link. Three embedded voice cases skipped for the missing external MELPe reference and one optional packet check skipped for missing tshark. The integration pair passed 44 RLSU tests and 63 ARQ controller tests. The latter emitted Python ResourceWarnings for subprocess stderr pipes at shutdown. The original controller code is preserved for parity.

## Performance against Phase 1

All **725 observations in 117 groups passed**. All eleven measured child binaries matched their Phase 1 SHA-256 digests. Phoenix used the Phase 2 build with the expanded guide, so its hash differs. The supplementary transfer series passed all 15 checks. The [per-profile comparison](https://github.com/Alex-Pennington/mARScom-audit/blob/866fc71b1bbe9be2492261bf0d712834c1f22abe/phase3/comparison.csv) and [build map](https://github.com/Alex-Pennington/mARScom-audit/blob/866fc71b1bbe9be2492261bf0d712834c1f22abe/phase3/build-inputs.json) distinguish the child builds from the pinned harness inputs.

| Offline measure | Phase 1 | Phase 3 |
|---|---:|---:|
| Exact payload decodes | 297/297 | 297/297 |
| ALE words found at −4, −6, −7, −8 dB, out of 480 each | 478, 462, 331, 100 | 478, 462, 331, 100 |
| False ALE words | 0 | 0 |
| Channelizer median, 5 seconds at 8 MS/s | 220 ms | 230 ms |
| ARQ goodput at 0% loss | 1,490.25 bit/s | 1,489.49 bit/s |
| ARQ goodput at 10% loss | 1,173.49 bit/s | 1,173.04 bit/s |
| Simulated SIS inbox median | 1,639.82 ms | 1,639.51 ms |
| Simulated SIS frame ACK median | 2,538.53 ms | 2,541.96 ms |

**Decoder latency needs a controlled repeat.** Median elapsed time rose in 69 of 99 decoder profiles. The median of per-profile percentage changes was +11.19% overall. The corresponding changes were +14.98% for 110A, +20.42% for Appendix C and +5.88% for Appendix D. Each profile has three trials. Other jobs shared the host during part of the run. This establishes functional parity while leaving the timing difference unresolved. Repeat on an idle host before adopting latency limits.

## Reproduce

Use Linux, Git, Node 22, CMake 3.20+, GCC with C++20 support, the [Phase 1 Python requirements](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/requirements.txt) and Python 3.12. For timing, install the Phoenix development prerequisites in the [baseline guide](https://github.com/Alex-Pennington/mARScom-audit/blob/d4773f981cb9cbda72a91287ea0699f128a37e71/REPRODUCE.md). Choose one command from the index checkout with a new destination.

```sh
# Download pinned sources and check the contracts
sh verify-phase3.sh ../contracts-check
# Also build and run native and controller tests
PHASE3_BUILD=1 sh verify-phase3.sh ../build-check
# Include both timed series and write comparison.csv
PHASE3_TIME=1 LINK_CPU=4 sh verify-phase3.sh ../timed-check
```

The timed runner needs four available CPUs and taskset. Set LINK_CPU to an allowed logical CPU. The [script](verify-phase3.sh) uses the unmodified Phase 1 runner and pinned fixtures with binaries built from the new children and the Phase 2 appliance. Phase 1 results remain archived separately. No hardware or on-air performance is certified by this release.
