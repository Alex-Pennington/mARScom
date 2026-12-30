# Phase 8 · Integrated station tests

[Audit harness](https://github.com/Alex-Pennington/mARScom-audit/tree/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8) · [Browser scenarios](https://github.com/Alex-Pennington/mARScom-web/tree/32de45fdc57f9cf7448a2995df64e47db33ca2b0/e2e-roundtrip) · [Release verifier](verify-phase8.sh) · [Phase 7](PHASE7.md)

## What the tests connect

Chromium drives the Web operator interface. Apps serves the WebSocket, forms, records and receipts. Network handles message dispatch and its STANAG 5066 SIS client. Station runs the controller and keying gate. Link supplies ALE and the 5066 node and channel. Modem encodes and decodes simulated 110A audio. The tests use the reconciled contract and the same six production browser files as Phase 7.

| Scenario | Evidence |
| --- | --- |
| Two stations | Browser sends and receipts in both directions. Each confirmation names the service, channel and station identification behavior. A separate test verifies that EMCON revokes an ALE grant. |
| Three stations | B sends through A to C. The test checks the forwarded copy, automatic receipt, ALE call and release, standing grants and revocation. A's key log records machine, routing, automatic QSL and ALE operations. |
| Protected traffic | Release sends a held tape part. The peer requests a missing part and receives the resend. The test also checks inbox retransmission and CARD_SEND against the receiving core. |
| No controller | The send stops before confirmation. The sender's queue and recipient's inbox stay unchanged. |

The Phase 7 historical loopback tests still describe a controller-free configuration. Phase 8 exercises their protected operations on a separate simulated station. No production interlocks were changed.

## Results

[Five browser cases](https://github.com/Alex-Pennington/mARScom-audit/blob/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8/results/browser.json) and all [73 native tests](https://github.com/Alex-Pennington/mARScom-audit/blob/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8/native.csv) passed. The two-way walk took 55.9 seconds and checked the successful responses across 348 API calls. The relay walk took 105.3 seconds. These durations include browser and operator waits on simulated audio. Phase 1 has no directly comparable browser timing threshold.

The [first replay](https://github.com/Alex-Pennington/mARScom-audit/blob/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8/replay/comparison.csv) and [repeat](https://github.com/Alex-Pennington/mARScom-audit/blob/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8/repeat/comparison.csv) each matched 418 outcomes across 17 profiles. The repeat ran after the simulated stations stopped. The Phase 7 assembly also revalidated the 117 archived profiles.

| Median in milliseconds | Phase 1 | First | Repeat |
| --- | ---: | ---: | ---: |
| Direct SIS inbox · ACP127-R | 1639.82 | 1636.38 | 1650.07 |
| Direct SIS frame ACK · ACP127-R | 2538.53 | 2534.35 | 2540.10 |
| ARQ · loss-0 | 4122.66 | 4122.29 | 4121.96 |
| ARQ · loss-10 | 5235.58 | 5236.62 | 5235.66 |
| Loopback inbox · ACP127-O | 62.12 | 93.86 | 81.63 |
| Loopback inbox · ACP127-P | 60.85 | 99.20 | 80.39 |
| Loopback inbox · ACP127-R | 63.92 | 96.22 | 77.97 |
| Loopback inbox · ACP127-Z | 63.18 | 95.20 | 79.85 |
| Loopback frame ACK · ACP127-O | 102.44 | 101.73 | 102.42 |
| Loopback frame ACK · ACP127-P | 101.89 | 103.63 | 102.36 |
| Loopback frame ACK · ACP127-R | 102.04 | 102.93 | 103.08 |
| Loopback frame ACK · ACP127-Z | 101.52 | 103.02 | 101.69 |

Loopback inbox medians rose across all four precedences on both runs. Direct SIS and ARQ medians stayed close to baseline. The timing difference warrants investigation of inbox polling and queue scheduling under controlled load. The comparison cannot attribute the change to the controller because the loopback profile runs independently of it.

## Reproduce

Use a new directory on Linux. The default verifier rebuilds the pinned source assembly, rechecks contracts and validates archived evidence. Full mode compiles fresh binaries, rebuilds Web, runs the native tests, collects a new baseline replay and drives the browser tests.

```sh
sh verify-phase8.sh /tmp/mars-check
GALE_CHROME=/usr/bin/chromium PHASE8_FULL=1 sh verify-phase8.sh /tmp/mars-run
```

Use the Phase 7 toolchain plus pyserial 3.5 in the active Python environment. The station fixtures require local multicast loopback, pseudo-terminals, Unix sockets and the free ports listed in pair/G/tests/rt_stand.py. Run one harness at a time. The verifier reads the original repositories only to build disposable, remote-free compatibility trees.

## Limits

The stand uses synthetic service tables, fake radio interfaces and local RTP audio. Process groups and fixture peer identities substitute for systemd units. This checks application behavior and simulated transmissions. Real systemd isolation, physical PTT, RF propagation, hardware audio and field performance still require separate testing.
