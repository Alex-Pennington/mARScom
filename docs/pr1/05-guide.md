# Alpha test guide | Install, change and restart

**PR1 · Draft · Candidate 12 · No radio**

Do not start a test from this draft. Wait for your invitation. This is an installation from the internet. The planned
USB stick is not part of this test.

## Test card

Use only these fictitious values. Keep the radio, the receiver, the control cables and the keying devices disconnected.
Leave radio silence (EMCON) **on**. Never approve a send.

**The installer prints how to turn radio silence off with F11 and `y`. Do not do that in this test.** It also prints
`guided_setup.py` commands and lines with "manual". You do not need them here.

| Entry | Test value |
| --- | --- |
| Station call | `TEST-A` |
| Service | ARS (Amateur Radio Service) |
| Encryption | Off |
| Your ARS address | `TESTA`, later `TESTZ` |
| Your node address | `0x101` |
| Channels | Keep the supplied list |
| Radio | No transmitter |
| First contact | Name `FAR`, address `TESTB`, node address `0x102` |
| Second contact | Name `NEXT`, address `TESTC`, no node address |

A contact is a name in your address book. A node address is the number of a station for data links. They are two
separate entries. When you remove one, the other can stay.

## 1. Check the computer

Read the [requirements](03-support.md). Open a copy of the [report form](06-report.txt). Write down the start time. If
you need help at a step, write down that step. A hint counts as help.

**Watch the screen lock.** Allow half an hour or more for the installation. A locked screen can hide a password
question. Unlock the screen from time to time and look. Or open **Screensaver** in the menu, switch the lock off, and
switch it on again after the test.

If **Update Manager** opens, close it. Do not start updates during the test.

Your invitation gives two commits: INSTALLER and INDEX. Both have 40 characters. If one is missing, stop.

## 2. Get the installer

Open a terminal with Ctrl+Alt+T. Run `git --version`. If the computer says that Git is missing, install it. Only this step
uses `sudo`, and the computer can ask for your password:

```sh
sudo apt update
sudo apt install git
```

If this command asks **Do you want to continue? [Y/n]**, type `Y`. Then run:

```sh
git --version
```

When `git --version` prints a version, run these lines as your normal user, without `sudo`. Put your two commits in place
of INSTALLER and INDEX.

```sh
git clone https://github.com/Alex-Pennington/mARScom-station.git
cd mARScom-station
git checkout INSTALLER
export MARSCOM_INDEX_REF=INDEX
git rev-parse HEAD
printenv MARSCOM_INDEX_REF
```

`git checkout` may print a long text with the words **detached HEAD**. That is correct here.

The last two lines show the two commits. Compare them with your invitation. If one is different, stop.

Keep this folder in its place after the installation. The station uses it. If you open a new terminal before the
installation is complete, go to the folder again and give the `export` line again.

## 3. Install

```sh
scripts/install.sh --guided
```

Do not use sudo with this command. If you started it already from [PR1.md](../../PR1.md#install-pr1) and see **Select the
display**, do not run it again. Continue with item 1.

1. **Select the display.** Select **Local browser**.
2. **Select the equipment to check.** Select **No transmitter**.
3. The installer checks the computer. If it refuses, write down the reason and stop.
4. It asks to install the station programs and the startup check. Type `Y`. Type your password only when the computer
   asks for it. Do not write it in the report. After the `Y` the installer compares the two commits. If it says
   **REFUSED: This folder and the version list are not of the same version**, nothing was changed. This is the one case in
   which you start again: do what the [known limits](04-limits.md) say, and write it down as a hint.
5. Wait for stages 0 to 10. Stage 2 (packages) and stage 4 (message core) can take long, on a slow computer hours.
   From time to time the screen shows **The installer still works**. Do not stop the installer, and do not close the
   window. Stay near the computer: it can ask for your password again during the installation, and then it waits for you.
   If a stage fails, write down the stage, the name of the failed check and the time. Mark the installation **FAIL** and
   the later steps **NOT RUN**. Stop there, also when the installer offers to try again.

## 4. Enter the station details

The setup starts by itself after the installation. The bold words are on the screen.

**Wait for the setup.** Before it starts, the installer can show the address `http://127.0.0.1:4101/` and say that you can
give the call of the station there. Do not use it now. Give the call in the setup, as below.

1. Enter the station call of the test card. If the setup says that the station has another call already, stop: the
   computer is not clean.
2. Select ARS. For the encryption select **Off**. The setup says that the ARS key is published. Read the
   question and type `Y`.
3. Enter your ARS address and your node address. The first run does not ask for channels: it takes the supplied list.
4. For the radio, select **No transmitter**.
5. Add both contacts. For the second one, press Enter when the setup asks for the node address. Leave the next name
   empty to finish.
6. The list **YOUR VALUES** opens. To correct a value, select its number. Press Enter to finish.
7. At **INSTALL NOW?** select **Install**. If a question about a radio opens, stop.
8. Read the review. It lists each change. Compare it with the test card, then type `Y`.
9. Wait for **The installation is complete**. A check of the station follows at once. Write down its result, and any
   text that names a problem.

`stop` at a question leaves the setup. It keeps a draft. A draft does not change the station.

## 5. Restart and check

Restart the computer and sign in. Open `http://127.0.0.1:4101/` in the browser. The screen must show that radio silence
(EMCON) is **on**.

Without a radio, the screen also shows some warnings. These are expected: **health warn, 1 problem(s)**, **station
controller isn't answering**, **RX not available** and **TX ORDER OFF**. Open the health screen and write down what the
problem is. Compare each warning with the [known limits](04-limits.md). Continue only when it is listed there or here,
and radio silence is on. If you see another warning, write it down and stop.

Then run these lines in a terminal, one at a time. They change nothing and send nothing.

```sh
~/.local/bin/marscom-setup --check
~/.local/bin/appliance-cli api setup_status
~/.local/bin/appliance-cli api identity_get service=amateur
~/.local/bin/appliance-cli api book_list
```

The first command can show the result of the check at the last start, and then **Check now:**. The line after that must
say **Station services are running. Checked values agree. Radio silence (EMCON) is on.** Read it to its end. The check
compares the station with your saved setup, also the node addresses. The other commands show the station call, your address and the
contacts of the station. `amateur` is the internal name of ARS.

| Check | After the first restart | After the change, and again after the second restart |
| --- | --- | --- |
| Check of the station | Values agree | Values agree |
| Radio silence | On | On |
| Station call | TEST-A | TEST-A |
| ARS address | TESTA | TESTZ |
| Contacts | FAR and NEXT | NEXT only |

If a command does not run, write **BLOCKED** for that check. If it runs and shows another value than the table, write
**FAIL**.

## 6. Change values and check again

1. Open **mARScom Station Setup** from the desktop menu. The list **YOUR VALUES** opens.
2. Select **ARS: your address**. Change it to `TESTZ`.
3. Select **ARS: node addresses of the other stations**, then **Remove a station**. Remove `TESTB`. Then
   press Enter one more time to go back to **YOUR VALUES**.
4. Select **Address book**, then **Remove a station**. Remove `FAR`. Keep `NEXT`. Then press
   Enter one more time to go back to **YOUR VALUES**.
5. Press Enter to finish. Select **Install**. The review must list the new address, the removal of `FAR` and the
   removal of the installed ARS list of node addresses. Write down what it lists. Then type `Y`. The computer can ask
   for your password.
6. The window of the setup stays open at the end. Read the result and write down its last text. Then press Enter to close
   the window.
7. Do the checks of step 5 now, before the restart. Write down the results.
8. Restart the computer. Do the checks again.

If a removed value comes back, or a kept value is gone, write it down as FAIL. Do not repair it.

## 7. Return the report

Give each step its own result. Write down the first refusal, the help that you got, and each difference between the
setup and the station. Mark each step that you did not reach **NOT RUN**. A difference is a failure, also when the
installer reported success.

Use only the private way of your invitation. This test does not prove reception, transmission, or an installation
without the internet.
