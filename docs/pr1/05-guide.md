# Alpha test guide | Install, edit and restart

**PR1 · Review draft · C8 reference only · No radio**

Do not start a test from this draft. Wait for a build and instructions
approved for you. If the build changes, the reviewer must check the commands
and labels again. This is a source installation. The planned USB stick and
the separate one-command installer are outside this exercise.

## Test card

Use only the following fictitious values on a clean, isolated test computer.
Keep the radio, receiver, control cables and keying devices disconnected.
Leave radio silence (EMCON) **on**. Never select **Make the station ready to
transmit**. Never approve a send or release radio silence.

| Entry | Test value |
| --- | --- |
| Station call | `TEST-A` |
| Service | `ARS` (Amateur Radio Service) |
| Encryption | `Off` for this exercise |
| Your ARS address | `TESTA`, later `TESTZ` |
| Your node address | `0x101` |
| Channels | Keep the supplied ARS list |
| Radio | `No transmitter` |
| First contact | Name `FAR`, address `TESTB`, peer node `0x102` |
| Second contact | Name `NEXT`, address `TESTC`, no peer node |

A contact is a name in your address book. A peer is a station with a
data-link node number. Removing one does not prove that the other is gone.

## 1. Check the computer and the test kit

Read the [requirements](03-support.md). Open a copy of the [report form](06-report.txt).
Record the build and start time. If you need help, write down the first step
where you need it. A hint counts as assistance.

The invitation must include the Station checkout, both revision numbers,
a matching command to set `MARSCOM_INDEX_REF` and a private report route.
Stop if any item is missing. Never select a moving branch in place of the
supplied revision. Open a terminal in the supplied folder as the station user.
Use the supplied command to set the index revision. Keep this terminal open.
Check the two entries against your invitation. The first must show the
Station revision and the second must show the index revision. If either
one is blank or different, stop.

```sh
git rev-parse HEAD
printenv MARSCOM_INDEX_REF
```

Check the proposed installation.

```sh
scripts/install.sh --dry-run --screen none --keep-desktop
```

Read the plan. It must keep the desktop. If a check fails, stop and record
the reason. A dry run does not prove that installation will finish.

## 2. Install the programs

This step installs packages, changes system services and disables
ModemManager. Use the test computer only. Run the following command.

```sh
scripts/install.sh --screen none --keep-desktop
```

Enter your local password only at the computer's sudo prompt. Do not put it
in the form. Check that the installer completes through stage 10, the lock
check, with no failure. A working screen alone is insufficient. Stop on
any failed test or lock warning. Do not skip tests or use a reset option.

## 3. Enter the station details

In the same terminal, start the C8 editor. Use this same command to edit
the station later. The editor saves your choices in
`~/.config/marscom-station-files`. Keep that folder private.

```sh
python3 scripts/guided_setup.py
```

1. Enter the station call from the test card. The editor keeps a call once
   the station uses it. If a different call is already present, stop.
2. Select **ARS**. Select **Off** for encryption. Read the confirmation.
   Type **Y** only if the stated choice agrees with the card.
3. Enter your ARS address and your node address. Keep the supplied channels.
4. Select **No transmitter**. Add both contacts. When asked for the second
   peer's node number, press Enter. Leave the next name blank to finish.
5. Read **YOUR VALUES**. Select a row to correct a value. Press Enter to
   finish. At **INSTALL NOW?**, select **Install**. If the installer asks
   whether the station has a monitor, answer **n** to keep the desktop path.
6. Wait for the installation result. Stop if a radio safety question appears
   or the station says it kept different values.

In the editor, type `stop` at a question to leave. It can keep a draft.
A saved draft does not establish that the station uses those settings.

## 4. Restart and check the running station

Restart the computer. Sign in again. Follow the checks below. In step 5,
do the checks once before the second restart and once after it.

### Checks

Open `http://127.0.0.1:4101/` on the test computer. Look for
**radio silence ON (EMCON)** on the station screen.
A practice display reports a separate state. If the station is in practice,
the call is missing or radio silence is off, stop.

Use a terminal in the supplied folder. Run these inspection commands one
at a time. Do not paste the output into a public report.

```sh
scripts/install.sh --verify && echo "Record matches"
systemctl --user is-active appliance-core
systemctl is-active gale-rx
~/.local/bin/appliance-cli api setup_status
~/.local/bin/appliance-cli api identity_get service=amateur
~/.local/bin/appliance-cli api book_list
```

Look for **Record matches**, then **active** twice. Find the call, the
`addresses` list and the contact names in the last three answers. The
internal service name for ARS is `amateur`. Check the installed peer file
separately. This check reports file contents, not a working radio link.

```sh
folder="$HOME/greybeard-ale/local/amateur"
peer="$folder/peer_5066_addresses.txt"
if ! test -d "$folder" || ! test -x "$folder"; then
    echo "Cannot check the peer folder"
elif test -f "$peer"; then
    cat "$peer"
elif test -e "$peer" || test -L "$peer"; then
    echo "Unexpected peer file type"
else
    echo "No peer file"
fi
```

If a command fails or you cannot check the folder, mark that check
**BLOCKED**. Only **No peer file** confirms that the file is absent.

| Check | After first restart | After edit and again after second restart |
| --- | --- | --- |
| Station call | TEST-A | TEST-A |
| ARS address | TESTA | TESTZ |
| Contacts | FAR and NEXT | NEXT only |
| Installed peer file | TESTB with node 0x102, possibly with leading zeros | No peer file |
| Services and EMCON | Both active, silence on | Both active, silence on |

## 5. Edit and repeat the checks

1. Restore the supplied index setting in the new terminal. Repeat the two
   revision checks in step 1. If the revisions match, run
   `python3 scripts/guided_setup.py` again.
2. In **YOUR VALUES**, select **ARS: your address**. Change it to `TESTZ`.
3. Select the ARS node addresses of the other stations. Select **Remove a
   station** and choose `TESTB`. Return to **YOUR VALUES**.
4. Open **Address book**. Remove `FAR`. Keep `NEXT`. Check the summary.
   Record whether the editor names each removal and asks for confirmation.
   C8 may omit that preview. Do not guess at an unclear choice.
5. Finish and install the changes as in step 3. Check the running station
   immediately, before you restart. Record the result. Restart again and
   repeat the same checks.
   If a removed value returns, record the failure. Do not repair it by hand.

## 6. Return the result

Record a separate outcome for each step. Report the first refusal, the help
you needed and anything the editor showed differently from the running
station. Mark steps you could not reach **NOT RUN**. A mismatch is a failure
even if the installer reported success.

Use only the private route supplied with the test. Keep the computer isolated
until the reviewer tells you how to restore it. This exercise provides no
proof of reception, transmission, offline installation or full alpha readiness.
