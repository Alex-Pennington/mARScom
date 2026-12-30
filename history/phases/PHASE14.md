# Phase 14 · Safety and authorization

[Verify locally](verify-phase14.sh) · [Simulation and timing evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/99c07c76af85b9c8e57ab31f359c6f8d1111f798/phase14) · [Inherited priorities](PRIORITIES.md)

## Seven P0 reports

| Rank | Report | Finding and software disposition |
| ---: | --- | --- |
| 1 | [Network #5](https://github.com/Alex-Pennington/mARScom-network/issues/5) | A later machine grant could release old transport ACKs. Require the same service and grant from receipt to controller handoff. Ignore message ID prefixes when identifying operator traffic. Busy revoke retries already existed and passed the simulated checks. |
| 2 | [Apps #9](https://github.com/Alex-Pennington/mARScom-apps/issues/9) | The keyed path lost the selected orderwire service. Network now carries it through completion and checks the route again before handoff. Broadcast and unlisted recipients are covered. |
| 3 | [Station #22](https://github.com/Alex-Pennington/mARScom-station/issues/22) | Explicit modem refusals already blocked live forwarding. Reject contradictory status, errors and null verdicts too. Failed 110A results cannot publish a stale payload file to the core. |
| 4 | [Station #9](https://github.com/Alex-Pennington/mARScom-station/issues/9) | The upstream hourly limit was retired. Data, ALE and ARQ completion logs now carry the original order service, including delayed results. The retired cap remains disabled. |
| 5 | [Apps #11](https://github.com/Alex-Pennington/mARScom-apps/issues/11) | Protected member bundles lacked a sealed plan. Check the member card, seal the service-specific plan, verify the issuer and install the plan privately on the intended box. Paper, removable-file and simulated radio delivery use the same signed text. |
| 6 | [Station #8](https://github.com/Alex-Pennington/mARScom-station/issues/8) | The old guide described CAT unkey bytes. The [replacement guide](https://github.com/Alex-Pennington/mARScom-station/blob/39c24b9d26057a05f89b842faf6e33012693b133/docs/m8-dummy-load.md) covers RTS/DTR, watchdog checks and service loss. |
| 7 | [Apps #6](https://github.com/Alex-Pennington/mARScom-apps/issues/6) | The extracted ALE path already held AMD text for confirmation and sent a boolean on approval. Tested invalid consent, text length, character set, incompatible options and emitted operator claims in both builds. Corrected the API example. |

## Operating decisions

* Pre-grant receipt expiry is a conservative local authorization rule. The transport ACK and automatic BBS QSL have separate grants. Explicit operator orderwires may wait for the selected service's machine grant.
* Use [the first-pack procedure](https://github.com/Alex-Pennington/mARScom-apps/blob/46df89421c03d00e4f8dbac5054fd4b6bc66d091/appliance/docs/crypto.md#first-mars-startup-pack) for services with message encryption enabled. Use the configured service name. A named member pack fails without a checked card or private source plan. Use a generic directory or explicit `directory_only=Y` for enrollment without frequencies. Protect private plaintext source and installed files. Controller activation remains a separate operation.
* The [bench agent](https://github.com/Alex-Pennington/mARScom-station/issues/34) owns physical acceptance. Software verification does not authorize live transmission.

## Reproduction

Run `bash verify-phase14.sh /path/to/new-directory` to check the historical baselines, assemble the pinned overlays, verify contracts, exercise the Station regressions and check archived evidence. Use `PHASE14_FULL=1` with the [workflow dependencies](../../.github/workflows/performance.yml) for a fresh build, simulated controller run and performance catalog. `PHASE14_STRICT=1` makes timing reviews fail that live run.

| Component | Revision |
| --- | --- |
| Apps | [46df89421c03d00e4f8dbac5054fd4b6bc66d091](https://github.com/Alex-Pennington/mARScom-apps/commit/46df89421c03d00e4f8dbac5054fd4b6bc66d091) |
| Network | [4f8c4f759c2bbb6cc110f06a5353d3ed5d313586](https://github.com/Alex-Pennington/mARScom-network/commit/4f8c4f759c2bbb6cc110f06a5353d3ed5d313586) |
| Station | [39c24b9d26057a05f89b842faf6e33012693b133](https://github.com/Alex-Pennington/mARScom-station/commit/39c24b9d26057a05f89b842faf6e33012693b133) |
| Audit | [99c07c76af85b9c8e57ab31f359c6f8d1111f798](https://github.com/Alex-Pennington/mARScom-audit/commit/99c07c76af85b9c8e57ab31f359c6f8d1111f798) |

## Results

All 73 native checks, both standalone ALE checks and five simulated end-to-end cases passed. The layer, API, 47 guide pages, scanner, controller and SIS checks passed. The historical baseline covers 725 observations in 117 profiles. Each new network replay matched 418 outcomes in 17 profiles.

One of three concurrent inbox batches exceeded the 20.82 ms p95 review threshold at 40.09 ms. After the simulator stopped, the three Phase 14 batches measured 12.96, 18.66 and 14.73 ms. The Phase 13 comparison measured 15.33, 11.91 and 14.75 ms on the same CPUs. Keep the concurrent timing result under review.

The full network replay showed eight timing reviews with competing load and three after it stopped. The latter were ACP127-O enqueue (15.96 ms), frame ACK (46.56 ms) and inbox (41.26 ms) at p95. No hard limit failed. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) remains a separate performance investigation.
