# Known limits and what to do

**PR1 · Draft for testers · Candidate 12**

**Stop at once** if radio silence is off, a send question opens, a radio is found, or the setup warns that transmit is
not locked. Do not confirm, do not try again, and do not change a safety setting. Write down the step and the exact
warning, without private data.

## Installation and changes

| What you see | What to do |
| --- | --- |
| A check of the system, the disk or the account fails | Compare with the [requirements](03-support.md). Use another spare computer. Do not change the check |
| A download stops, or a stage fails | Wait for the report of the installer. It checks first that transmit is locked. Write down the stage and the time. For this test, stop there: do not choose the retry |
| A core test fails, also when the others pass | Stop. Write down the name of the test and the time. This can happen on a slow computer. It is a result: mark the installation FAIL |
| The setup says that a value was changed on the station, and asks 1 or 2 | You changed it on the station screen. **1** keeps the value of the station, **2** uses the value of the setup. Nothing changes before the Y at the end |
| A contact with 2 characters, or only digits, is accepted, but a message to it is refused later | Known. Use the contacts of the guide. [Apps 59](https://github.com/Alex-Pennington/mARScom-apps/issues/59) |
| SETTINGS accepts a call, and then the station refuses it | The screen has an older rule than the station. [Web 54](https://github.com/Alex-Pennington/mARScom-web/issues/54) |
| You want to install a later version over this one | Do not do it in this test. The update from candidate 10 or 11 has its own page: [update](08-update.md) |
| The installer says **REFUSED: This folder and the version list are not of the same version** | One of the two commits is wrong or missing. **Do not type the commands that the screen shows.** Compare both commits with your invitation. Give the correct `git checkout` and `export` lines, write this down as a hint, and start again. In an update, use the lines of the [update page](08-update.md) |
| The right side of the station screen is cut off | The page needs a window that is 1280 pixels wide. Make the window larger. If the display is too small, use another computer |
| The top line of the station screen says "health warn, 1 problem(s)" | Open the health screen and write down its text. With less than 10 GB free it says that recording pauses. That does not stop this test |
| The Received box says that the station controller is not answering, soon after a start | Known without a radio. Write it down and continue |
| The screen says "RX not available: no modem-rx folder" after a start | Known without a radio. Write it down and continue |
| In practice mode, the bottom line says "practice EMCON off" | That line is about the practice copy, not about the station. The band at the top must say that the real station is in radio silence (EMCON). If the band does not say it, stop |
| A practice message is checked and not sent | This is by design. The practice mode only checks a message |

## Why this test excludes transmission

- **Waiting messages.** A message that has its `y` already and waits in the OUTBOX **goes out when you turn radio
  silence off.** Look at the OUTBOX first, and cancel each message that you do not want to send. The question of F11
  shows how many messages wait.
- **A missing test of the PTT line.** The station does not send without this test. The screen says the reason before
  the question "Send it?".
- **Content check.** In synthetic cases the check showed a text with a few wrong bits as verified. No receiver was seen to
  make this error. [Modem 99](https://github.com/Alex-Pennington/mARScom-modem/issues/99)
- **Received messages.** A message that waits for the database when the message core stops is lost. Do not use this
  version for operational traffic.

Do not try to repeat these faults with a radio. Use the [report form](06-report.txt) for what you see in the test.
