# Skywave Proofs | What the station test showed

**PR1 · Draft page copy · Evidence reviewed 30 December 2026**

## Candidate 8 | Two development stations

Two stations exchanged a message after a restart. The receiving station
had the exact text. Both transmitters fed dummy loads, which absorb radio
power. This result says nothing about range on an on-air path or how easily
a new operator can install the station.

**Build.** The fifth C8 freeze used [index 026e613c](https://github.com/Alex-Pennington/mARScom/tree/026e613cd3fe676150ff31faa887dfe2eb8bc68d),
assembled Station `f5ffd461` and core `7d616659`. The results below are
**reported by the project**. The documentation review checked the version
records and sources. It did not repeat the runs or inspect the raw bench data.

| What was checked | Reported result | Limit |
| --- | --- | --- |
| Software checks (T0) | 32 passed. One skipped because lint was not configured. | The skipped check has no result. |
| Integration checks (T1) | 39 passed. | These checks alone do not prove that a radio works. |
| First station run (T6) | Setup stopped at the station screen. The next setup raised a transmit lock alarm. | Both failures count. A working screen cannot overrule a failed check. |
| Second station run (T6) | All 27 steps passed in one run on the same build. | The payload modes in this run were 600S, 75S, 75L and 1200S. MELPe voice was absent. |
| First message after restart | The operator used 11 key presses, including the release of radio silence. The other station received the exact text. | This does not prove the key count when radio silence is already off. |

[Software and build report](https://github.com/Alex-Pennington/mARScom/pull/112) ·
[Station results and exclusions](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/ROADMAP.md#step-2-complete-the-open-conditions)

## Received text and checked text are different observations

The inbox can show text before the content check finishes. For the first
message, the check reported 391 of 391 bytes about six seconds after the
text appeared.
For another message it reported **810 of 1,943 bytes** and showed a partial
check. The other bytes remain unverified. Do not count them as known errors
or as correct bytes. Record the displayed text and the check result separately.

## Limits that affect an alpha test

C8 can accept an old send confirmation after radio silence ends. A long
database lock can also lose a message. See [known limits](04-limits.md).
A bench pass does not remove these risks.

**Candidate 9 is pending.** A result on a development build applies only
to that build. The next entry needs an exact version, its checks, its failures
and its exclusions. The project has made no Stage 8 decision here.

## Earlier mode results

The earlier tables below belong to the versions and dates shown in each
row. A historical pass for a mode does not add that mode to the C8 run.
Link quality, work in progress, skipped and failed rows are separate from
passes. The 27 station steps are not individual mode tests.
