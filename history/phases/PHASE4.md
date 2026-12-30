# Phase 4 · Station extraction

[Station ab23334](https://github.com/Alex-Pennington/mARScom-station/tree/ab233348b419a9954728949ba1c287df97cfa933) owns the radio drivers, receive scheduler, scanning and capture, clock handling, controller and keying interlocks. The [Phase 3 inputs](PHASE3.md) and [Phase 2 contracts](PHASE2.md) stay pinned. Greybeard and Phoenix remain read-only fixtures.

## Who controls the radio?

| Boundary | Responsibility |
|---|---|
| Service tables, channels and scan plans | Station selects an allowed service, channel and schedule slot. Link supplies the UTC slot parser. |
| gale_rx and scan_driver | Station owns claims, priority, tuning and readback, scanner holds, release, recovery and deferral. |
| gale_key and tuner | The controller requests keying. The keying service checks the peer, authorization and interlocks. Tuning and antenna switching remain subject to the station's safety checks. |
| Modem and link | Provide waveform, DSP, ALE, SIS and ARQ implementations. They have no separate authority to key the radio. |
| Phoenix | Supplies the network client and higher-level delivery policy. Application receipt stays separate from local transmission. |

## What was verified

The release check compares the station extraction with the reference and rejects duplicate ownership with modem or link. It installs 292 station paths into a disposable pair. The two adjusted status tests verify the default ARQ timeout of 120,000 ms separately, then check for leaked frequencies. Production behavior is unchanged.

* All ten native build checks passed, including simulated RTL-SDR and recorder tests from Phase 1, CAT audio, control socket, spool recovery, scanner lag, retune recovery, source selection and schedule rollover.
* Across [1,028 integration cases](https://github.com/Alex-Pennington/mARScom-station/blob/ab233348b419a9954728949ba1c287df97cfa933/verification/suites.csv), the recorded suites had 992 passes, 35 skips and one timing failure. One CAT audio visit fell short of the listening window. The unchanged test passed three isolated retries. Treat timing under concurrent load as an open check.
* The controller accounted for 148 passes and two optional voice-codec skips. The keying service accounted for 240 passes and 27 retired direct-terminal cases. The remaining skips were five CAT vector or history cases and one Arduino firmware compile. Some passing mock-service tests emitted resource warnings and broken-pipe diagnostics during teardown.
* The [paired scanner replay](https://github.com/Alex-Pennington/mARScom-station/blob/ab233348b419a9954728949ba1c287df97cfa933/verification/replay.json) used three generated 20-second IQ recordings. Both scanners recovered the same 24 expected words on the correct service and channel with identical metadata. Scanner and engine SHA-256 digests matched the retained reference builds. Median replay times were 2,608 ms for the reference and 2,558 ms for the extraction. Three trials on a shared host do not establish a speedup.
* The Phase 2 API, 47 guide pages, layer rules, controller dispatch, scanner verbs and SIS vectors passed. The archived Phase 3 comparison against all 117 Phase 1 groups and both supplemental link series was revalidated. Phase 4 did not rerun the 725 historical timing observations. Those scenarios omit live station timing.

## Reproduce offline checks

Use a non-root Linux account with Git, Node 22, CMake 3.20+, GCC with C++20 support, Python 3.12, pyserial 3.5 and the [pinned audit requirements](https://github.com/Alex-Pennington/mARScom-audit/blob/866fc71b1bbe9be2492261bf0d712834c1f22abe/requirements.txt). Activate the Python environment first. Choose one [verification command](verify-phase4.sh) from the index checkout with a new destination. Source downloads require GitHub access.

```sh
# Verify pins, archived evidence and contracts
sh verify-phase4.sh ../check-station
# Also build replay targets, run CTest and compare synthetic signals
PHASE4_BUILD=1 sh verify-phase4.sh ../build-station
# Also run the longer fake-device integration suites sequentially
PHASE4_FULL=1 sh verify-phase4.sh ../test-station
```

The scripts do not install services or connect to a station. Physical radios, antenna switching, real PTT timing, deployment and on-air safety remain unverified. Keep live operation outside this release gate.
