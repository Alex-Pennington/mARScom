# Phase 6 · Application host

[Apps source](https://github.com/Alex-Pennington/mARScom-apps/tree/421b3b262cc6340e469294d2eb60db34161f29f6) · [Ownership and build instructions](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/README.md) · [Verify this release](verify-phase6.sh)

Apps, Network and Contracts now generate the complete C++ appliance source tree without needing a Phoenix checkout. The release verifier uses the original repositories as read-only references through the [Phase 5 pins](PHASE5.md). The resulting Phoenix integration tree is `c5d4ff63ad983d0954de90bc8e0e8f97f8bc5511`.

## Boundaries

| Owner | Responsibility |
|---|---|
| Apps | Operator sessions and activity counters, ACP 126/127/201, file attachments, BBS, forms, training, records, SQLite, line API, loopback WebSocket host, voice payloads and 47 guide pages |
| [Network](https://github.com/Alex-Pennington/mARScom-network/tree/730857ecd998bf0bbda4864ed631f9a1e559637b) | Routing, forwarding, queue dispatch, retry and delivery policy, SIS clients and 14 sections supplied to four shared source templates |
| [Contracts](https://github.com/Alex-Pennington/mARScom-contracts/tree/498c5256d43d988aa976c94b81f7e1b0a1f2ba42) | Command schema, dependency registry, guide hashes, controller and SIS checks |
| Station, Link and Modem | Radio authorization, link and waveform processing. Apps supplies the Codec2 and MELPe wrappers to the integrated tools tree. |
| Web | Browser client and UI. The WebSocket server runs in Apps. |

The host compiles one Store implementation from Apps. Network's standalone compatibility copy remains at its Phase 5 pin. Assembly rejects incompatible storage headers. A smaller persistence interface remains future work.

## What passed

* All 427 host paths were reconstructed. Production sources matched Phase 5 byte for byte. One audio test needed an explicit algorithm header for std::sort. Twelve voice paths matched the integrated Greybeard fixture.
* All [73 native checks](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/native.csv) passed across two batches and a separate run of test_greybeard after its executable finished building. Coverage includes migration, isolated training, BBS, forms, ACP, file integrity, session counters and both API transports. The seven contract tests and cross-repo checks covered 186 API commands, 47 pages, layer dependencies and 11 SIS vectors.
* The [paired API probe](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/workflows.json) produced identical results before and after extraction. It fetched all 21 forms, checked BBS machine mode was off, rejected two invalid uploads and verified four binary attachments of 1, 64, 512 and 1,024 bytes. The receiving session counted four messages and zero duplicates.
* [Voice tests](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/voice.log) had 56 passes and two skips for the external MELPe streaming library. A passing test emitted a resource warning when reading a browser fixture. The [Codec2 replay](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/codec2.log) used synthetic speech at 1200 bps over 110A 1200S, 1200L and 2400S, clean and at 10 dB. All six cases recovered 24,056 bits without error and reproduced all 160,000 direct-decode samples.

## Phase 1 comparison

All [418 outcomes across 17 profiles](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/results/comparison.csv) matched Phase 1. The [release binary hashes](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/results/manifest.json) matched Phase 5 for the host, node and channel simulator. This comparison uses the same fixture Git metadata. The host's embedded build ID therefore still describes Phoenix. Use the Apps commit above to identify this release.

| Median, milliseconds | Phase 1 | Phase 6 |
|---|---:|---:|
| Direct SIS inbox | 1,639.82 | 1,641.89 |
| Direct SIS frame ACK | 2,538.53 | 2,535.39 |
| ARQ with 10% seeded loss | 5,235.58 | 5,236.54 |

Loopback timing remains variable. Routine and Flash frame ACK p95 reached 201 and 200 ms in the first pass, compared with 109 and 114 ms at baseline. A [second 100-message run](https://github.com/Alex-Pennington/mARScom-apps/blob/421b3b262cc6340e469294d2eb60db34161f29f6/verification/loopback.csv) measured 106 and 105 ms. Each precedence had only 25 observations per run. These measurements do not establish tail-latency parity. Production database contention, live radio performance and external MELPe quality remain unverified.

## Reproduce

Use the [Phase 5 prerequisites](PHASE5.md#reproduce), including OpenSSL 3. For the full run install Codec2 tools or set GALE_CODEC2_ROOT to a local package tree. The recorded run used Debian Codec2 1.2.0-3. The optional MELPe provider stays external. Choose one command from this checkout with a fresh destination.

```sh
# Download pins, verify both assemblies, contracts and archived results
sh verify-phase6.sh ../check-apps
# Also build the full appliance, run CTest and compare the paired API probe
PHASE6_BUILD=1 sh verify-phase6.sh ../build-apps
# Also build the simulator and modem, run voice checks and repeat timing
PHASE6_FULL=1 sh verify-phase6.sh ../time-apps
```

The scripts use temporary databases and local sockets. They do not deploy services or key a radio. The [Phase 5 verifier](verify-phase5.sh) reproduces the previous release.
