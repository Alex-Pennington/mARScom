# What the station test showed

**PR1 · Draft page text · Candidate 12 · 1 January 2027**

## Candidate 12 | Two development stations

Two stations exchanged a message after a restart. The receiving station had the exact text. Both transmitters fed dummy
loads, which absorb the radio power. This result says nothing about range on the air, or about how easily a new operator
can install the station.

**Version.** Index [495d6b6](https://github.com/Alex-Pennington/mARScom/tree/495d6b6b2aac39693c8adc2c61086a4046cfc9fc), station assembly `8d4f53b2`, core `be53bfae`. The project
reports the results below. The writer of this page read the version records and the sources. He did not repeat the runs.

| What was checked | Reported result | Limit |
| --- | --- | --- |
| Software checks (T0) | Passed | They do not include the unit group, a set of small tests. Before the freeze, 28 of its 29 targets passed; one target is not complete |
| Integration checks (T1) | Passed | They do not prove that a radio works |
| New setup of both stations | Passed | These setups use approved station files, not the Station Setup that a tester uses |
| Station run (T6) | All 27 steps passed in one run, at the first try | Payload modes 600S, 75S, 75L and 1200S only. No MELPe voice |
| First message after a restart | 11 key presses, with the release of radio silence. The other station had the exact text | The count with radio silence already off is not proved |
| Transmit test of Station Setup | Candidate 12: passed on a virtual computer with a simulated radio. On a real radio it was done with candidates 10 and 11. With candidate 11: one tone into the dummy load, and the answer "no" to the question about the TX light took the PTT line step back | Not repeated on a real radio with candidate 12. The record does not say if a person looked at the TX light |
| Clean installation with Station Setup | Passed on a virtual computer with Linux Mint 22.3, without a radio, with the final commits: installation by the guide, restart, and the checks of step 5. Step 6 of the guide (change of values and second restart) was done with candidate 10 only. With a simulated radio it passed on an earlier join of candidate 12 | Not a real computer, not a real radio, and not a new operator |
| Update from candidate 11, and from candidate 10 | Passed on virtual computers without a radio, with the final commits. The values, the contacts, the node addresses and a waiting message stayed. From candidate 10, a missing `git checkout` line mixes the versions without a warning: see the [update page](08-update.md) | Not part of the test of a new operator |

[Results and exclusions](https://github.com/Alex-Pennington/mARScom/blob/main/ROADMAP.md#step-2-complete-the-open-conditions) ·
[Software and build report](https://github.com/Alex-Pennington/mARScom/pull/166)

## Received text and checked text are different

The inbox can show a text before its content check ends. The check then says how many bytes it verified. Bytes that are
not verified are not known errors, and they are not proved correct. Write down the text and the check result separately.
A known fault can show a wrong text as verified: see [known limits](04-limits.md).

## Not in this test

MELPe voice, the payload modes other than the four above, a first message with radio silence already off, a complete
Station Setup on a computer with a real radio, a radio with separate adapters for control and PTT, 34 of the radio
models, Ubuntu 24.04, and an installation with a station monitor.

## Earlier versions

A result belongs to one version. The results of candidates 4 to 11, with their failures, are in the roadmap. A pass of a
mode in an earlier version does not add that mode to candidate 12.
