# Phase 7 · Operator interface

[Web release](https://github.com/Alex-Pennington/mARScom-web/tree/23cd9e0dd1f41e620827d933984db76621ea59cd) · [Results and limitations](https://github.com/Alex-Pennington/mARScom-web/blob/23cd9e0dd1f41e620827d933984db76621ea59cd/verification/RESULTS.md) · [Browser step timings](https://github.com/Alex-Pennington/mARScom-web/blob/23cd9e0dd1f41e620827d933984db76621ea59cd/verification/browser-times.csv) · [Previous phase](PHASE6.md)

## Ownership

| Component | Source and boundary |
| --- | --- |
| Operator interface | Web owns the kiosk, screens, keyboard and mouse handling, languages, bundled fonts and development field manuals. The terminal and audit tools retain their original station-relative paths under the operator overlay. |
| Protocol | Web owns the browser transport and generated TypeScript. Contracts v1 owns the 186 commands. Apps owns the 47 guide pages, WebSocket server, API and persistent state. |
| Integration | Web owns browser tests. Station supplies the tuner simulator and retains hardware and interlocks. Link supplies link-quality test helpers. Neither module is embedded in the production JavaScript. |

The release starts with the [Phase 6 pair](verify-phase6.sh). The verifier stages 455 historical Web paths and checks the 44 operator files against the station tree. It preserves the Phase 2 API and guide checks. Greybeard and Phoenix remain read-only inputs. The operator scripts still use the assembled station for their non-UI dependencies.

## Reproduce

Use a short, new destination on Linux. The default runs the inherited checks including the Phase 1 archive comparisons, then checks the Web sources and generated bindings. Build mode adds two clean locked builds, an offline scan, bundle comparison and unit tests. Full mode adds Chromium, the real Apps host with temporary state, a synthetic service and the dedicated controller-refusal test. Allow free loopback ports 4101, 4102, 4110, 4111, 4173 and 5173. Use Node 24, npm 11, Python 3, the Phase 6 build dependencies and a local Chromium executable.

```sh
sh verify-phase7.sh /tmp/web-check
PHASE7_BUILD=1 sh verify-phase7.sh /tmp/web-build
GALE_CHROME=/usr/bin/chromium PHASE7_FULL=1 sh verify-phase7.sh /tmp/web-full
```

To run the historical pair suite too, set PHASE7_LEGACY=1 alongside PHASE7_FULL=1. Its failures propagate. Seven protected flows expect a confirmation that the current controller-free host refuses. The roundtrip uses line API sends and receipts with browser verification. The fresh setup check uses a dummy transmitter and checks the queue only. Successful UI transmission through a controller, physical radios and deployed kiosk hardware remain unverified.

## Performance scope

The two builds produced six identical files. The archived 418 outcomes across 17 profiles matched, with no new radio replay. Phase 1 had no browser latency threshold. The paired browser observations record local waits, polling and rendering. A single walk per build cannot establish a performance trend. Future audits should repeat the walks under a fixed load and report per-step distributions separately from network delivery time.
