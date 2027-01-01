# Practice card

**Candidate 12 · Internal review · No radio**

Use this card only after [PR1 steps 1–6](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/05-guide.md) and [V1](INSTALL.md#check-after-the-setup) pass. Keep the two report files on another device or on paper. Use invented words. A practice check supplies no radio signal, message delivery or receipt.

## Stop at once

Leave real radio silence (EMCON) on. Do not press F11. If a send question opens, decline it with `n` and stop. Stop for a radio connection, an unlocked transmitter, a live queue change or radio silence off on the real station. Record the first problem and mark later steps NOT RUN.

The left side of the title bar can show the **TRAINING** screen name even when practice is off. The badge on the right, the ON or OFF row and the band below the title identify the active store. The help line warns that the real station could still transmit. That general warning is separate from the live band. In practice, **practice EMCON off** refers to the simulated copy. Wait for the band to confirm that the real station is in radio silence before continuing.

C12 queues a multi-message request in full or leaves it out entirely. Practice must add nothing to the live queue. Never submit a live request to check this rule.

## Practice checks

| Step | Action | Required observation |
| --- | --- | --- |
| P1 | Open `http://127.0.0.1:4101/` after the second restart | Real radio silence is on. No training badge |
| P2 | Press F8 for Station setup, then `t` | The row reads **OFF: the station's own store** |
| P3 | Press `t`. Read **Enter Practice traffic?** and press `y` for this question only | The ON row and right-hand TRAINING badge appear. Within ten seconds the band confirms **The real station is in radio silence (EMCON).** Stop if it does not |
| P4 | Press F8 to leave setup, then F2. Enter `TRAIN-NCS` in To, choose ARS if offered, leave the field and add an invented subject and one line | The form accepts the entries. Record any validation text that remains after leaving To |
| P5 | Press Ctrl+Enter once in practice | No confirmation opens. The help line begins **not sent: Practice traffic is on**. Record the full sanitized line. Stop on any other result |
| P6 | Press Esc to leave the field and Esc to leave the form. Confirm only **Leave and drop what is typed?** | The form closes without sending |
| P7 | Leave practice on, restart and open the local screen | Practice is off, the badge is absent and real radio silence is on |
| P8 | Use F8 and `t`. Check OFF. Enter practice again as in P3. Press `t` and confirm only **Leave Practice traffic?** | The row returns to OFF and the right badge disappears. The screen name can stay |
| P9 | Leave setup with F8. Press F5 to inspect OUTBOX | The live store has no practice message. If one appears, stop without sending or deleting it |
| P10 | Run all four checks from step 5 of the PR1 guide | Values match the second restart. Record the current result and any difference |

## What to record even when the check passes

The [earlier automated trial](https://github.com/Alex-Pennington/mARScom/issues/138) saw a zero sample count while the Received list held six items, a **clock not set** notice and a temporary empty-To warning while typing. Record the counts if visible, clock text, whether a Service selector appears and any warning before and after leaving To. These are observations to check again. Do not require that they recur. An unresolved validation error blocks the next step.

## With the network disconnected

After P10, unplug any network cable. For Wi-Fi, have the computer forget any network it could rejoin. Simply turning Wi-Fi off can allow it to reconnect at sign-in. Confirm there is no external connection and keep local loopback available. Record how you disconnected. Do not edit station data. Keep the stop rules in force. Record a failed check and skip dependent steps. Reconnect only after the disconnected checks are over.

| Step | Action | Required observation |
| --- | --- | --- |
| D1 | Open the local screen and press F1 | Screen and help open. Ignore any suggestion to show a card to a keymaster. Record the prompt without following it |
| D2 | Return home with F10. Repeat P2–P6, then leave practice through the exit question in P8 | The same local refusal appears and the badge goes away |
| D3 | Restart with the network still disconnected. Sign in, check the network status again and open the local screen | No external connection after sign-in. Real radio silence remains on |
| D4 | Only if D3 passed, run all four PR1 step 5 checks again | Compare with P10 and record the result under Check now |

If the computer reconnects at D3, mark D3 FAIL and D4 NOT RUN. If you cannot check the connection, mark D3 BLOCKED and D4 NOT RUN. Neither result demonstrates a disconnected restart.

Use the [report instructions](REPORT.md). The earlier test disconnected a virtual link. D1 checks whether help opens. It cannot establish the accuracy of the 37 guide cards, which await human review. A person has yet to walk these C12 steps, including a physical disconnect. The exercise cannot establish long-term clock accuracy, zero outside requests or installation without internet.
