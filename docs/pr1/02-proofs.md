# What the station test showed

**PR1 · Draft page text · Candidate 11 · 31 December 2026**

## Candidate 11 | Two development stations

Two stations exchanged a message after a restart. The receiving station had the exact text. Both transmitters fed dummy
loads, which absorb the radio power. This result says nothing about range on the air, or about how easily a new operator
can install the station.

**Version.** Index [e146bd3](https://github.com/Alex-Pennington/mARScom/tree/e146bd37f28bb08ca4d5fd28c594c38c9fde130a), station assembly `f65d8a22`, core `b8e51f32`. The project
reports the results below. The writer of this page read the version records and the sources. He did not repeat the runs.

| What was checked | Reported result | Limit |
| --- | --- | --- |
| Software checks (T0) | 32 passed, 1 skipped | The skipped check has no result: there is no lint configuration |
| Integration checks (T1) | 39 passed | They do not prove that a radio works |
| New setup of both stations | Passed | These setups use approved station files, not the Station Setup that a tester uses |
| Station run (T6) | All 27 steps passed in one run, at the first try | Payload modes 600S, 75S, 75L and 1200S only. No MELPe voice |
| First message after a restart | 11 key presses, with the release of radio silence. The other station had the exact text | The count with radio silence already off is not proved |
| Transmit test of Station Setup | Candidate 11: one tone on a real radio, into the dummy load. The answer "no" to the question about the TX light took the PTT line step back | The record does not say if a person looked at the TX light |
| Clean installation with Station Setup | Passed on a virtual computer with Linux Mint 22.3: with a simulated radio on the join before the last one, and without a radio with the final commits | After the earlier join, only tests, a checksum and links changed. Not a real computer, not a real radio, and not a new operator |
| Update from candidate 10 | Passed on a virtual computer without a radio, with the final commits. The values, the contacts, the node addresses and a waiting message stayed. A missing `git checkout` line mixes the versions without a warning: see the [update page](08-update.md) | Not part of the test of a new operator |

[Results and exclusions](https://github.com/Alex-Pennington/mARScom/blob/main/ROADMAP.md#step-2-complete-the-open-conditions) ·
[Software and build report](https://github.com/Alex-Pennington/mARScom/pull/154)

## Received text and checked text are different

The inbox can show a text before its content check ends. The check then says how many bytes it verified. Bytes that are
not verified are not known errors, and they are not proved correct. Write down the text and the check result separately.
A known fault can show a wrong text as verified: see [known limits](04-limits.md).

## Not in this test

MELPe voice, the payload modes other than the four above, a first message with radio silence already off, a complete
Station Setup on a computer with a real radio, a radio with separate adapters for control and PTT, 34 of the radio
models, Ubuntu 24.04, and an installation with a station monitor.

## Earlier versions

A result belongs to one version. The results of candidates 4 to 10, with their failures, are in the roadmap. A pass of a
mode in an earlier version does not add that mode to candidate 11.
