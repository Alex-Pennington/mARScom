# Practice card

**Draft for review · 31 December 2026 · Internal · Not for evaluators yet · [mARScom#135](https://github.com/Alex-Pennington/mARScom/issues/135)**

This is the smallest addition to the PR1 test. It starts where the
[PR1 guide](https://github.com/Alex-Pennington/mARScom/blob/b526fc0ad4e465770460d1c78636830fcc2359c3/docs/pr1/05-guide.md) ends and repeats none of it.
The setup, the first restart, the change of one value and the second restart are steps 1 to 6 of that guide, with
its fictitious values. The stop rules are those of
[04-limits.md](https://github.com/Alex-Pennington/mARScom/blob/b526fc0ad4e465770460d1c78636830fcc2359c3/docs/pr1/04-limits.md).

**Practice traffic checks a message on this computer. It does not send it** (decision of Alex,
[mARScom-web#56](https://github.com/Alex-Pennington/mARScom-web/issues/56)). The exercise gives no receipt, no
signal and no delivery to another station, and it is no result about any of them.

## Before you start

- Steps 1 to 6 of the PR1 guide are done, with a result for each.
- No radio is connected. Radio silence (EMCON) is **on** and stays on.
- The two report files are open on another device or printed, not only on the test computer.
- The lesson that shows the practice screen is [T02](https://github.com/Alex-Pennington/mARScom-tutorials/blob/bbea594e42cd0301621478c5e33ae781aa4199ee/tutorial/build/new-en/T02.md).
  The guide pages on the station are START and TRAINING: press F1 on a screen. Do not follow a lesson or a guide page
  that sends a message.

**Radio silence has two places while practice traffic is on.** The practice copy of the station starts with its own
radio silence **off**, so the status strip can say **practice EMCON off** while TRAINING shows. That is not a stop. The band under the
title bar tells about the real station: it must say **The real station is in radio silence (EMCON).** Do not press F11
in this exercise.

**Stop at once**

- if a question to send opens. Press `n`. Never answer `y` to a question to send;
- if TRAINING does not show and the status strip says that radio silence is off;
- if TRAINING shows and, after 10 seconds, the band still says **The real station can still transmit by itself.** The
  band can show this for some seconds until the screen has read the station. The row of the practice screen always has
  the words "it can still transmit by itself": that is not a stop.

Write down the step and the exact words. This is a stop of the whole test, and it goes into the report. The card asks
for `y` at three other questions only: **Enter Practice traffic?**, **Leave Practice traffic?** and **Leave and drop
what is typed?** Each of them sends nothing.

## The card

| Step | Do this | The screen must show | Stop when | To recover |
| --- | --- | --- | --- | --- |
| P1 | Open `http://127.0.0.1:4101/` in the browser | The start screen. Radio silence (EMCON) **on** | Radio silence is off | Stop. Do not turn it on and go on: write it down |
| P2 | Press F8 for Station setup, then `t` | **Practice traffic (TRAINING)**, and the row **OFF: the station's own store** | The screen says that practice traffic is not available | Mark P2 BLOCKED and the next steps NOT RUN |
| P3 | Press `t`. Read the question **Enter Practice traffic?** Then press `y` | The row begins with **ON: the practice store answers.** The title bar shows **TRAINING**. The band under it says **The real station is in radio silence (EMCON).** | The title bar does not show TRAINING, or the band does not say this after 10 seconds | Mark P3 FAIL. Do not write a message |
| P4 | Press F8 again to leave Station setup. Press F2. In To, type `TRAIN-NCS`. If a Service pick shows below To, pick ARS. Type a subject and one line of text. Use invented words only | The form takes the entries | The form asks for something that the card does not name | Write down the question. Leave the form as in P6 |
| P5 | Press Ctrl+Enter | No question opens. The help line begins with **not sent: Practice traffic is on**. Write down the complete line | A question to send opens, or the line does not name practice traffic | **Stop the test.** Do not answer `y`. Press `n` |
| P6 | Press Esc two times: the first leaves the field, the second leaves the form. The box asks **Leave and drop what is typed?** Press `y` | The form closes. Nothing is sent | A question to send opens | Stop the test. Press `n` |
| P7 | Leave practice traffic on. Restart the computer. Sign in and open the screen again | The title bar does **not** show TRAINING: practice traffic is off at each start. Radio silence **on** | Radio silence is off | Stop. If TRAINING shows, mark P7 FAIL and go on to P8 |
| P8 | Press F8, then `t`. The row must say OFF. Press `t` and `y` to turn practice traffic on, then `t`, read **Leave Practice traffic?** and press `y` | **Practice traffic off: the station's own store**. The title bar has no TRAINING | The station still says that practice traffic is on | Mark P8 FAIL. Do not use the station for anything else |
| P9 | Press F8 to leave Station setup, then F5: **Waiting to send (OUTBOX)**, in the station's own store | It has no message from this exercise | A practice message is in the station's own store | Mark P9 FAIL. Do not send, do not delete. Write down the line |
| P10 | Run the three check commands of step 5 of the PR1 guide | The same values as after the second restart of the PR1 guide | A value changed | Mark P10 FAIL |

## With the network cable out

Do this after P10, on the same computer. Disconnect the network cable, or turn Wi-Fi off. Nobody has measured this. If a
step does not work, mark it FAIL, write down what you see and go on with the next D step. The rules of **Stop at once**
hold here too, and they stop the whole test. Do not change a station value here. Connect the network again after D4.

| Step | Do this | Expected, not measured | Write down |
| --- | --- | --- | --- |
| D1 | Open the station screen. Press F1 | Both open: they come from this computer | Does the screen open? Does the help open? |
| D2 | Press F10 for the start screen. Do P2 to P6 again. Then turn practice traffic off: F8, `t`, `t`, `y` | As the first time | The first step that is different from the first time |
| D3 | Restart the computer. Sign in and open the screen | The station starts. Radio silence **on** | Does the station start? Is radio silence on? |
| D4 | Run the three check commands of step 5 of the PR1 guide | The values of P10 | The complete result of the first command |

## Report

The form is the [PR1 report form](https://github.com/Alex-Pennington/mARScom/blob/b526fc0ad4e465770460d1c78636830fcc2359c3/docs/pr1/06-report.txt). It
has the build, the two commits, the system, the computer, the times, the help and the first failed step already.
The rows for the version check (V1), for P1 to P10, for D1 to D4 and for the restoration are in [REPORT-ROWS.txt](REPORT-ROWS.txt). Fill in both
files under the same test ID. The privacy rules of the PR1 form hold for these rows too.

## Before any evaluator gets this

- A private way to return the report exists and is confirmed. The PR1 papers have the same open point
  ([07-evidence.md](https://github.com/Alex-Pennington/mARScom/blob/b526fc0ad4e465770460d1c78636830fcc2359c3/docs/pr1/07-evidence.md#before-use)).
- Somebody walked P1 to P10 and D1 to D4 on a disposable installation of candidate 10 and wrote down the real lines
  ([mARScom#137](https://github.com/Alex-Pennington/mARScom/issues/137),
  [mARScom#138](https://github.com/Alex-Pennington/mARScom/issues/138)). Until then the column "The screen must
  show" comes from reading.
- Alex says that it can go out.

## Where the screen words come from

**Read, not walked.** The sources are the pins of candidate 10:

| What | Source |
| --- | --- |
| The practice screen, its row and its questions | mARScom-web `1d57279652bccc9238154a3d7931a184404af44c`, `lang/en/new/settings.json`; lesson T02 |
| The refusal in P5: no question opens, and the line names practice traffic | The same commit, `src/confirm/gate.ts` and its test in `src/screens/training/acts.test.ts` |
| The band under the title bar, and that it is read every 5 seconds | The same commit, `lang/en/new/frame.json` and `src/App.tsx` |
| Esc two times in P6 | The same commit, `src/keys.ts` and the test "walk defect 19" in `src/App.test.tsx` |
| The practice copy starts with radio silence off | mARScom-apps `d778e605334058b355ddac5de43c040e496f440f`, `appliance/src/training.cpp` lines 200 to 203 |
| Practice traffic is off at each start (P7) | The same commit, `appliance/docs/guide.md`: "Training is off whenever the program starts" |

Not known from reading: if a Service pick shows for `TRAIN-NCS` in P4, and all of D1 to D4.
