# Practice card and extra report rows

**Draft for review · 31 December 2026 · Internal · Not for evaluators yet · [mARScom#135](https://github.com/Alex-Pennington/mARScom/issues/135)**

This is the smallest addition to the PR1 test. It starts where the
[PR1 guide](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/05-guide.md) ends and repeats none of it.
The setup, the first restart, the change of one value and the second restart are steps 1 to 6 of that guide, with
its fictitious values. The stop rules are those of
[04-limits.md](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/04-limits.md).

**Practice traffic checks a message on this computer. It does not send it** (decision of Alex,
[mARScom-web#56](https://github.com/Alex-Pennington/mARScom-web/issues/56)). The exercise gives no receipt, no
signal and no delivery to another station, and it is no result about any of them.

## Before you start

- Steps 1 to 6 of the PR1 guide are done, with a result for each.
- No radio is connected. Radio silence (EMCON) is **on** and stays on.
- The lessons that show these screens are [T02](https://github.com/Alex-Pennington/mARScom-tutorials/blob/bbea594e42cd0301621478c5e33ae781aa4199ee/tutorial/build/new-en/T02.md)
  and [T04](https://github.com/Alex-Pennington/mARScom-tutorials/blob/bbea594e42cd0301621478c5e33ae781aa4199ee/tutorial/build/new-en/T04.md).
  The guide pages on the station are START, TRAINING and GW-STEPS: press F1 on a screen.

**Stop at once** if a question about a send to the air opens, if the status strip shows that radio silence is off,
or if the title bar does not show **TRAINING** when the card says that it must. Do not answer `y`. Write down the
step and the exact words. This is a stop of the whole test, and it goes into the report.

## The card

| Step | Do this | The screen must show | Stop when | To recover |
| --- | --- | --- | --- | --- |
| P1 | Open `http://127.0.0.1:4101/` in the browser | The start screen. Radio silence (EMCON) **on** | Radio silence is off | Stop. Do not turn it on and go on: write it down |
| P2 | Press F8 for Station setup, then `t` | **Practice traffic (TRAINING)**, and the row **OFF: the station's own store** | The screen says that practice traffic is not available | Mark P2 BLOCKED and the next steps NOT RUN |
| P3 | Press `t`. Read the question **Enter Practice traffic?** Then press `y` | The row begins with **ON: the practice store answers.** The title bar shows **TRAINING** | The title bar does not show TRAINING | Mark P3 FAIL. Do not write a message |
| P4 | Press F8 again to leave Station setup. Press F2. In To, type `TRAIN-NCS`. Type a subject and one line of text. Use invented words only | The form takes the three entries | The form asks for something that the card does not name | Write down the question. Leave the form with Esc |
| P5 | Press Ctrl+Enter | The screen **refuses the send**. It names practice traffic as the cause. Write down the exact line | A question to send opens, or the line does not name practice traffic | **Stop the test.** Do not answer `y`. Press `n` |
| P6 | Start a second message. Before Ctrl+Enter, leave the form with Esc. If the screen asks about your text, answer that you leave it | The form closes. No message is written | A message appears that you did not make | Write it down. Do not delete it |
| P7 | Restart the computer. Sign in and open the screen again | Write down if the title bar shows **TRAINING** or not. Radio silence **on** | Radio silence is off | Stop |
| P8 | Press F8, then `t`. If practice traffic is on, press `t`, read **Leave Practice traffic?** and press `y` | **Practice traffic off: the station's own store**. The title bar has no TRAINING | The station still says that practice traffic is on | Mark P8 FAIL. Do not use the station for anything else |
| P9 | Open the list of messages that wait to be sent, in your own store | It has no message from this exercise | A practice message is in your own store | Mark P9 FAIL. Do not send, do not delete. Write down the line |
| P10 | Run the three check commands of step 5 of the PR1 guide | The same values as after the second restart of the PR1 guide | A value changed | Mark P10 FAIL |

What the station shows in P7 is not known before the test. Both answers are a result; write down which one you saw.

## Extra rows for the report

The form is the [PR1 report form](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/06-report.txt). It
has the build, the two commits, the system, the computer, the times, the help and the first failed step already.
Add only these rows, on the same copy. Mark each PASS, FAIL, BLOCKED or NOT RUN.

```
Step   Observation                                        Result
P1     Start screen, radio silence on                     ________________
P2     Practice traffic screen, row says OFF              ________________
P3     Practice traffic on, title bar shows TRAINING      ________________
P4     Practice message written with invented words       ________________
P5     Send refused, cause is practice traffic            ________________
P6     Second message left, nothing written               ________________
P7     After restart: TRAINING shown? (yes or no) ______  ________________
P8     Practice traffic off, own store                    ________________
P9     Own store has no practice message                  ________________
P10    Station values as before the exercise              ________________

Exact line of the refusal in P5 ______________________________________
Any question to send to the air? If yes, stop. Step and words ________
Time for P1 to P10 (minutes) _________   Help received in a P step? ___
Network cable in or out during P1 to P10 ____________________________
```

The rules of the PR1 form hold for these rows too: a test ID and no name, no real call, no real address, no
password, no key, no frequency, no raw log, no recording and no screenshot that is not edited.

## Before any evaluator gets this

- A private way to return the report exists and is confirmed. The PR1 papers have the same open point
  ([07-evidence.md](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/07-evidence.md#before-use)).
- Somebody walked P1 to P10 on a disposable installation of candidate 10 and wrote down the real lines
  ([mARScom#137](https://github.com/Alex-Pennington/mARScom/issues/137),
  [mARScom#138](https://github.com/Alex-Pennington/mARScom/issues/138)). Until then the column "The screen must
  show" comes from reading.
- Alex says that it can go out.

## Where the screen words come from

Read, not walked. The practice screen and its questions: lesson T02 as built from mARScom-web
`1d57279652bccc9238154a3d7931a184404af44c`. The refusal of a send: the TRAINING page of mARScom-apps at the pin of
candidate 10 ("The screen refuses to send it. No radio was keyed.") and the screen line "Practice traffic is on:
nothing is queued for the air in Practice traffic". The pinned START page offers training as the place to try each
screen. GW-STEPS has station steps that key a radio; the exercise does not open it.

Not known from reading, so the card asks the evaluator to write it down: if practice traffic stays on after a
restart (P7), and the exact place of the refusal line in P5.
