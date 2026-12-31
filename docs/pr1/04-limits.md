# Known limits and what to do

**PR1 · Draft for testers · Candidate 10**

**Stop at once** if radio silence is off, a send question opens, a radio is found, or the setup warns that transmit is
not locked. Do not confirm, do not try again, and do not change a safety setting. Write down the step and the exact
warning, without private data.

## Installation and changes

| What you see | What to do |
| --- | --- |
| A check of the system, the disk or the account fails | Compare with the [requirements](03-support.md). Use another spare computer. Do not change the check |
| A download stops, or a stage fails | Wait for the report of the installer. It checks first that transmit is locked. Write down the stage and the time. For this test, stop there: do not choose the retry |
| A core test fails, also when the others pass | Stop. Write down the name of the test and the time. This can happen on a slow computer. It is a result: mark the installation FAIL |
| "the station values are not a directory" in stage 2 of a repeated installation | Known, without effect. [Station 165](https://github.com/Alex-Pennington/mARScom-station/issues/165) |
| The setup says "amateur" in one line | It means ARS. [Station 165](https://github.com/Alex-Pennington/mARScom-station/issues/165) |
| The setup says that a value was changed on the station, and asks 1 or 2 | You changed it on the station screen. **1** keeps the value of the station, **2** uses the value of the setup. Nothing changes before the Y at the end |
| A contact with 2 characters, or only digits, is accepted, but a message to it is refused later | Known. Use the contacts of the guide. [Apps 59](https://github.com/Alex-Pennington/mARScom-apps/issues/59) |
| You replace the address of a contact, and the old address keeps its line in the list of node addresses | Known. Write it down. Do not repair it by hand. [Station 165](https://github.com/Alex-Pennington/mARScom-station/issues/165) |
| SETTINGS accepts a call, and then the station refuses it | The screen has an older rule than the station. [Web 54](https://github.com/Alex-Pennington/mARScom-web/issues/54) |
| You want to install a later version over this one | Do not do it in this test. Without the line `export MARSCOM_INDEX_REF=...` of the new version, an update joins files of two versions and still reports success. [Station 170](https://github.com/Alex-Pennington/mARScom-station/issues/170) |
| A practice message is checked and not sent | This is by design. The practice mode only checks a message |

## Why this test excludes transmission

- **Old questions.** A round trip and a repeat of a message can accept a yes to a question from before radio silence.
  Nothing transmits by itself, and both are refused during radio silence. This was read in the code and not
  tried. [Apps 58](https://github.com/Alex-Pennington/mARScom-apps/issues/58)
- **A wrong sentence in the guide on the screen.** The cards EMCON and MSG-SENDING say that each message still needs your
  `y` after you turn radio silence off. That is not true for a message that has its `y` already and waits in the OUTBOX:
  **it goes out when you turn radio silence off.** Look at the OUTBOX first, and cancel each message that you do not want
  to send. The question of F11 shows how many messages wait. The correction comes in a later version.
- **Open links.** Radio silence does not end a data link that was open before. Each key order of it is refused.
  [Station 160](https://github.com/Alex-Pennington/mARScom-station/issues/160)
- **Partial checks.** In one synthetic case the content check counted a wrong byte as verified. The message as a whole
  stayed "not verified". [Modem 94](https://github.com/Alex-Pennington/mARScom-modem/issues/94)
- **PTT line.** After a change of the PTT line on the station screen, each later setup ends as not complete, although
  the line works. [Station 164](https://github.com/Alex-Pennington/mARScom-station/issues/164)
- **Received messages.** A message that waits for the database when the message core stops is lost. Do not use this
  version for operational traffic.

Do not try to repeat these faults with a radio. Use the [report form](06-report.txt) for what you see in the test.
