# Known limits and what to do

**PR1 · Draft for testers · C8 historical baseline**

**Stop immediately** if radio silence is off, a send question opens, a radio
is detected, or setup warns that transmit is unlocked. Leave all radio
equipment disconnected. Do not confirm, retry a send, or change a safety
setting. Record the step and the exact warning without private data.

## Installation and editing

| What you see | What to do |
| --- | --- |
| A system, disk or account check fails | Compare the result with the [requirements](03-support.md). Use a suitable spare computer. Do not edit the check. |
| A download stalls or setup stops | Let the installer report its result. Record the stage and elapsed time. For this test, stop at the first failure. A normal update can leave mixed source versions. Do not switch to a fresh install to get past it. [Station 155](https://github.com/Alex-Pennington/mARScom-station/issues/155) |
| A core test fails, even if the rest passes | Stop. Keep the test name and time. Do not turn tests off. A slow C7 install failed and required an override to continue. [Index 111](https://github.com/Alex-Pennington/mARScom/issues/111) |
| The screen works but stage 7 fails | Record the failure. Later stages may not have run. A retry after an incomplete setup can also give a lock alarm. Treat every alarm as real. [Station 158](https://github.com/Alex-Pennington/mARScom-station/issues/158) and [159](https://github.com/Alex-Pennington/mARScom-station/issues/159) |
| Setup requests a receiver driver or radio safety confirmation | Stop. This exercise has no radio. The C8 driver refusal can omit the required file name. [Station 156](https://github.com/Alex-Pennington/mARScom-station/issues/156) |
| A call passes setup but fails a later check | The C8 checks disagree about length and form. Use the fictitious call supplied in the guide. Setup keeps a call already in use. Stop if it differs. [Apps 57](https://github.com/Alex-Pennington/mARScom-apps/issues/57) |
| A contact or peer disappears from the editor but stays on the station | Record both observations. Do not delete files by hand. This was reproduced in an isolated earlier test. A separate installer change awaits review. [Station 161](https://github.com/Alex-Pennington/mARScom-station/issues/161) |

## Why this draft excludes transmission

- **Old confirmation.** On C8, a simulated test accepted a pending send
  question after radio silence was turned on and then released. A person
  still answered yes. This was not an automatic transmission. Never answer
  an old send question. [Network 26](https://github.com/Alex-Pennington/mARScom-network/issues/26)
- **Other send paths.** A round-trip or retransmit dialog can also survive a
  change of radio silence. An existing link can keep requesting retries
  even when the keying service refuses them. These are separate cases.
  [Apps 58](https://github.com/Alex-Pennington/mARScom-apps/issues/58) ·
  [Station 160](https://github.com/Alex-Pennington/mARScom-station/issues/160)
- **Missing or repeated messages.** In a C8 test, a long database lock
  could lose a received message or an acknowledgment. Do not use this
  build for operational traffic. Report any missing or duplicate test text.
  [Network 27](https://github.com/Alex-Pennington/mARScom-network/issues/27)
- **Partial checks.** A synthetic modem case counted an incorrect byte as
  verified while the whole payload remained unverified. This was a separate
  offline experiment. Compare supplied test text directly, even if the
  display gives a byte count. [Modem 94](https://github.com/Alex-Pennington/mARScom-modem/issues/94)

Do not reproduce these faults with a radio. A separate team checks them.
Use the [report form](06-report.txt) for observations from the approved exercise.
