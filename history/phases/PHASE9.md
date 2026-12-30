# Phase 9 · Resolving loopback inbox latency

[Audit and raw trials](https://github.com/Alex-Pennington/mARScom-audit/tree/1e909c04d5bf4497d5e2edc2e2158ef6d44dfd14/phase9) · [First comparison](https://github.com/Alex-Pennington/mARScom-audit/blob/1e909c04d5bf4497d5e2edc2e2158ef6d44dfd14/phase9/replay/comparison.csv) · [Repeat](https://github.com/Alex-Pennington/mARScom-audit/blob/1e909c04d5bf4497d5e2edc2e2158ef6d44dfd14/phase9/repeat/comparison.csv) · [Verifier](verify-phase9.sh)

## Diagnosis

[Phase 8](PHASE8.md) recorded inbox medians of 93.9–99.2 ms and 78.0–81.6 ms across the four precedences. ACK medians stayed close to 102 ms. Each station slept for 100 ms between dispatch passes, even if a message arrived just after a pass. Since the benchmark submits the next message immediately after the last ACK, small changes in how the two station clocks align can shift most of that wait into inbox time. The sleep predates extraction. The runs isolate the delay but do not identify a particular extraction commit as its origin.

[Network](https://github.com/Alex-Pennington/mARScom-network/tree/666586fe42e57ff54a366a5343c86ec6de0ab712) now wakes its existing dispatcher when work becomes ready. [Apps](https://github.com/Alex-Pennington/mARScom-apps/tree/2c3132bf495842ddd3faa3c7066713915745e20a) opts in only for `--loopback-pair` with `--loopback-bps 0`. Polling on real links and rate-limited simulations is unchanged. The same scheduler enforces radio silence, precedence, holds and transmit gaps. The observer, service tables, persistence and Phase 1 baseline are unchanged.

## Results

The same [Phase 8 executable](https://github.com/Alex-Pennington/mARScom-audit/blob/8857145fd151764d0bcd6452c4ff2084145ec45e/phase8/binaries.sha256) reproduced the slowdown in the first control. Its second run gave much lower inbox medians, while p95 still exceeded 105 ms for every precedence. Varying when the next message arrived moved the old median from 46.4 to 96.1 ms across five offsets. With the fix those medians ranged from 9.9 to 12.1 ms.

Times below are median / p95 in milliseconds, measured from submission. Each entry covers 25 messages.

| Event | Phase 1 | Old host A | Old host B | New host A | New host B |
| --- | ---: | ---: | ---: | ---: | ---: |
| Inbox Z | 63.2 / 95.4 | 95.6 / 101.5 | 30.2 / 106.6 | 7.7 / 12.7 | 10.5 / 32.4 |
| Inbox O | 62.1 / 86.8 | 97.5 / 108.3 | 28.7 / 105.9 | 8.2 / 14.4 | 9.5 / 15.9 |
| Inbox P | 60.8 / 92.6 | 96.7 / 104.5 | 28.1 / 105.5 | 9.0 / 13.8 | 10.1 / 43.2 |
| Inbox R | 63.9 / 94.8 | 95.8 / 99.4 | 29.3 / 148.8 | 8.5 / 13.9 | 10.5 / 27.1 |
| Frame ACK Z | 101.5 / 113.5 | 101.9 / 109.2 | 102.9 / 201.8 | 10.7 / 18.4 | 13.9 / 36.0 |
| Frame ACK O | 102.4 / 111.0 | 102.7 / 110.1 | 101.8 / 203.9 | 10.4 / 16.9 | 12.2 / 21.5 |
| Frame ACK P | 101.9 / 116.2 | 102.1 / 108.1 | 102.6 / 205.2 | 11.7 / 18.5 | 13.7 / 49.1 |
| Frame ACK R | 102.0 / 108.6 | 101.3 / 106.3 | 102.5 / 210.3 | 10.6 / 16.7 | 12.7 / 37.6 |

The timing gate compares inbox and frame ACK median and p95 separately for each precedence against both Phase 1 and the Phase 8 repeat. Each replay matched 418 of 418 Phase 1 outcomes across 17 network profiles. The inherited archive verification also checked 117 profiles. Only the network subset was timed again.

## Integration

* All 73 native tests and four new queue tests passed. File checksums for four sizes, forms and BBS results matched the Apps fixture.
* The Phase 2 dependency checks, API and guide bindings, 47 documentation pages, controller, scanner and SIS checks passed.
* [Five browser cases](https://github.com/Alex-Pennington/mARScom-audit/blob/1e909c04d5bf4497d5e2edc2e2158ef6d44dfd14/phase9/runs/browser.json) passed. The simulated stand covered bidirectional messages and receipts, grant revocation, three-station forwarding, automatic QSL, ALE and protected traffic. Missing-controller refusal ran separately. A separate instant-loopback browser test passed both directions and checked 32 API calls against the schema.

The host was rebuilt from the two updated children. Unchanged modem, link and browser artifacts matched their pinned hashes. The stand uses synthetic radios and local RTP with fixture identities and process groups. Physical PTT, propagation, hardware audio and systemd isolation remain unverified. The measured improvement applies to instant loopback only.

## Reproduce

From this checkout, use a short, fresh destination. The default verifies pinned source, contracts and archived results. Full mode also builds the old and new hosts, reruns tests, collects new comparisons and drives Chromium.

```sh
sh verify-phase9.sh /tmp/mars-check
GALE_CHROME=/usr/bin/chromium PHASE9_FULL=1 sh verify-phase9.sh /tmp/mars-run
```

Use [the Phase 7 toolchain](PHASE7.md) on Linux with Python 3.11+, pyserial 3.5 and at least two available CPUs. Follow [the Phase 8 stand requirements](PHASE8.md#reproduce) for ports, sockets and multicast. Run one stand at a time. The verifier reads the original repositories for compatibility checks and prepares disposable local trees.
