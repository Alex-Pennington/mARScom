# The ten operator steps, from the USB stick to the first message

This is the plan for ROADMAP.md step 2 item 11 (issue #61). It changes no program.

## How to read this page

- **The screen flow in this page is a proposal.** The order of the ten steps is from ROADMAP.md.
- **"Today"** tells what a file holds. It comes from reading files. No program ran. No station was
  contacted. A file that exists is not proof that a step works.
- **"Missing"** tells what must be built. The numbers in brackets are issues. `#N` is an issue in this
  repository. `station#N` and `web#N` are issues in mARScom-station and mARScom-web. "No issue" means
  that no issue for this part was found.
- **Keys and decisions are planned counts.** Nobody measured them. A decision is a choice or a
  confirmation. A key is one key press. The count does not include text that the person types
  (a call, an address, a password).

Files were read at these commits: this repository `97ae4e0a`, mARScom-station `0b95e0f`,
mARScom-web `b9c869b`, mARScom-apps `1791064`. The tutorials were read on the branch
`tutorials/guide-cards`.

## Rules for all ten steps

These come from Alex's rulings and from ROADMAP.md.

1. The operator types no terminal command.
2. The keyboard is enough for each step. Each screen shows each key that it needs.
3. Nothing keys a radio before step 10. The one exception is a bench key step that a person confirms
   at the station.
4. The person can stop, restart the computer, and continue.
5. Encryption is set in the setup tool for each service. SETTINGS does not show it.
6. The software names no law of a country.
7. The practice exercise cannot transmit. The screen warns where practice does not change the real
   station.
8. Until the first version is released, steps 9 and 10 use a second station on a bench, with dummy
   loads.

The screen from another computer (an SSH tunnel) is not part of these steps. The person has a monitor
and a keyboard at the station.

## Rules for continue and check again (proposal)

- The station keeps one progress record: the step number, and what each check saw (for example the
  names of the ports and of the sound card).
- The record is not the proof. At each start, the screen does the checks of the completed steps again
  from the real state of the station. It opens the first step whose check fails.
- A restart never sends a message and never keeps a permission to send.
- A check that fails names what changed, and what the person does.

Today: no screen keeps a step number. The START guide page of the core lists seven items and marks
only the first one as done (mARScom-apps `appliance/src/guide.cpp`, `setup_steps`). The STEPS screen
reads the transmit steps from the keying service.

## Step 1. Start the computer from the USB stick

| Item | Plan |
| --- | --- |
| Start condition | A supported computer, the USB stick, no radio cable necessary |
| The person sees and does | Selects the stick in the start menu of the computer. The setup opens and checks the stick. A bar shows the check. The screen shows "Continue" and "Stop without a change" |
| Count | 1 decision, 2 keys, and the start menu key of the computer |
| Complete when | The setup screen is open and the check of the stick passes |
| Proof | A program that compares each file of the stick with the list on the stick. None yet |
| Stored | Nothing. After a restart, step 1 starts again |
| Most frequent problem | The computer starts from its disk. The person restarts and selects the stick. The short guide tells how (#70) |
| Also | A damaged file: the setup stops and writes nothing. The person makes the stick again |
| Invalid when | Another stick is used. Each start checks the stick again |
| Radio | Cannot be keyed: the setup opens no serial port (proposal). The live system masks ModemManager, because its probe can key a transmitter (proposal) |
| Today | A procedure for a plain Linux Mint stick (greybeard-ale-public `docs/station-build-voror.md`); see `docs/installation-needs.md` section 4 |
| Missing | The stick with all files and its list (#62). The start to the setup screen without a terminal (#63) |

The key for the start menu belongs to the computer maker. Our screen cannot show it before the stick
starts. The short guide must tell the person to read it from the first screen of the computer.

## Step 2. Examine the hardware and select the disk

| Item | Plan |
| --- | --- |
| Start condition | Step 1 is complete |
| The person sees and does | A list of what the computer has: memory, disks, network not needed. Each disk has its name, size and contents. The stick is marked and cannot be selected. The person selects one disk with the arrow keys and Enter |
| Count | 1 decision, 3 keys |
| Complete when | One disk is selected. The other disks and the stick are marked "not changed" |
| Proof | A program that lists disks by a stable name and size. None yet |
| Stored | Nothing on a disk. After a restart, the person selects again |
| Most frequent problem | Two disks look the same. The screen shows size, maker and existing systems. It selects nothing by itself |
| Also | Not enough space or memory: the setup stops with the needed value |
| Invalid when | A disk is added, removed or replaced. Step 3 reads the disks again before it writes |
| Radio | Cannot be keyed: no port is opened |
| Today | Nothing |
| Missing | Disk and hardware screen (#63). The minimum memory and disk (ROADMAP step 4 item 10; no issue) |

## Step 3. Confirm the installation and restart

| Item | Plan |
| --- | --- |
| Start condition | A disk is selected |
| The person sees and does | The screen names the disk and says that all its data is lost. The person types `ERASE` and presses y. The person sets the account password. A bar shows each stage. At the end the screen says "Remove the stick" and "Press Enter to restart" |
| Count | 3 decisions, 3 keys (y and two Enter), and the typed word and password |
| Complete when | The computer starts without the stick, the station screen opens, and the station cannot transmit |
| Proof | `scripts/install.sh --verify`, and stage 10 of the same script ("transmit locked") |
| Stored | The installed system, and the install record in the station user's home. An installation that stops continues or goes back (#64) |
| Most frequent problem | The computer starts from the stick again. The person removes the stick and restarts |
| Also | Power loss during the installation: the person starts from the stick again, and the setup offers "Continue" or "Start over" |
| Invalid when | `--verify` finds a changed program or unit |
| Radio | Cannot be keyed: the keying service is not enabled and not started. Stage 10 fails when it runs or when a transmit step record exists |
| Today | mARScom-station `scripts/install.sh` installs on an existing Linux, in a terminal, with a network. Each stage has its own check, so a second run continues |
| Missing | Installation from the stick with no network (#62, #63). Continue and rollback (#64). The complete result when the script runs alone (station#114, station#5) |

## Step 4. Enter the station identity and the service

| Item | Plan |
| --- | --- |
| Start condition | The station screen is open. The core asks for setup |
| The person sees and does | The setup tool asks, one screen each: the station call; the service (one of the installed services); the station's own address for that service; its STANAG 5066 node address. For each service it asks: encryption on or off. It explains the effect and the responsibility of the operator, and the person confirms with Y |
| Count | 5 decisions, about 12 keys |
| Complete when | Each value passes the checks of the install script, and the station files are written |
| Proof | `scripts/station_values.py check`, and the core call `setup_status` |
| Stored | The call in the core database. Own addresses and service tables in the station files. After a restart, the screen shows the values and continues at the first empty one |
| Most frequent problem | The call or an address has a wrong form. The screen marks the field and says what is correct. The call cannot change after the y, so the question shows it first |
| Also | The person does not know the node address: the screen says who gives it, and lets the person stop here |
| Invalid when | The service file changes, or its module changes |
| Radio | Cannot be keyed: the keying service does not run. Without an own address each send is refused |
| Today | mARScom-web `src/screens/Setup.tsx` asks for the call only (one field, Ctrl+Enter, y). STATION sets a service call (`a`). The check is in `station_values.py`. The `amateur` service table ships without encryption |
| Missing | The setup tool with all these values, one set of checks (#65). Encryption and the module for each service (#65; ROADMAP step 2 items 8 and 9). The name change to ARS (ROADMAP step 2 item 1; no issue found) |

The START page items about a card, a keymaster and a key tape depend on the service. A service that
needs them adds them here through its module (proposal). The amateur service does not need them for
the first message.

## Step 5. Confirm the radio, the control port and the sound card

| Item | Plan |
| --- | --- |
| Start condition | Step 4 is complete |
| The person sees and does | First the screen says: "Connect a dummy load, or switch the radio off." Then it lists the radio models and "No transmitter". It shows the ports and the sound card that it found. If it finds more than one, the person selects. The person selects the PTT line (`RTS` or `DTR`; there is no default). The screen lists the radio menu settings, and the person sets them on the radio |
| Count | 4 decisions, about 8 keys |
| Complete when | The screen shows what the station can do, or "receive only" |
| Proof | `tools/radio_install.py --radio MODEL --dry-run --json`. It asks the radio for its frequency and mode. It keys nothing. Exit 0 ready, 2 refused, 3 not found |
| Stored | The radio table, the controller settings and the port rules. After a restart the screen reads them and checks the devices |
| Most frequent problem | The radio does not answer: it is off, or its CAT speed is wrong. The screen says which setting to examine. "Try again" repeats the read |
| Also | No port or no sound card: connect the cable and try again |
| Invalid when | The serial port, the sound card, the radio model or the PTT line changes. A changed antenna setup removes the dummy load confirmation |
| Radio | Should not be keyed: no keying service runs. **A port can raise its control lines for a moment when a program opens it.** The dummy load or power-off question is the guard. A radio that takes transmit from its CAT port line needs that radio menu off |
| Today | `tools/radio_install.py` (no questions; flags and JSON), `tools/audio_setup.py`, `tools/station_devices.py`, data files in `plans/radios/`. The screens already show "receive only" and "LISTEN ONLY" for a service |
| Missing | The screen for this step (#65, #66). The radio list with tested models only (ROADMAP step 4 item 11; station#11). A route for the root changes from the screen, with no terminal (no issue) |

## Step 6. Examine the channels, the schedule and the clock

| Item | Plan |
| --- | --- |
| Start condition | Step 5 is complete |
| The person sees and does | The channel list of the service, by label. The person confirms that the licence permits these channels. The net schedule, which can be empty. The station time in UTC, next to the question "Is this time correct?" If it is not correct, the person types it |
| Count | 3 decisions, about 5 keys |
| Complete when | The screen and the radio control show the same channels, and the person confirmed the time |
| Proof | The controller's channel report compared with the core channel list. `chronyc tracking` when a time source exists. No one program does both yet |
| Stored | The channel tables and the schedule. The confirmations in the progress record |
| Most frequent problem | No network and no GPS: the clock is wrong. The person types the time |
| Also | A send channel row is missing, so a later send is refused (station#114). The setup must make these rows |
| Invalid when | A channel table changes, the computer loses its clock, or the service changes |
| Radio | Cannot be keyed: the controller does not tune while the keying service does not run |
| Today | CHANNELS and SCHEDULE screens. A public `amateur` channel table. The frame shows a UTC clock. The installer sets up chrony |
| Missing | The review screen with the two confirmations (#66). Time entry on the screen (no issue). Role channel rows from the setup (station#114) |

## Step 7. Do the practice exercise and the receive checks

| Item | Plan |
| --- | --- |
| Start condition | Step 6 is complete |
| The person sees and does | The exercise opens Practice traffic (TRAINING). The person reads one sample message, writes an answer and tries to send it. The screen refuses. F11 changes radio silence in the practice copy only, and the screen says so. The person leaves practice. Then the receive check: the screen shows the audio level from the radio or receiver, and "heard" for one message from the second station, when one is there |
| Count | 4 decisions, about 20 keys |
| Complete when | The exercise is complete, the receive check passes, and the station transmitted nothing |
| Proof | The core call `training_status` for the practice. The key log of the keying service holds no key. The receive check: none yet |
| Stored | The practice store (it stays until the person loads it again). The result of each check in the progress record |
| Most frequent problem | No receive audio. The screen says to examine the data cable first, then the input setting of the sound card |
| Also | The person thinks that practice silenced the real station. The screen says that it did not |
| Invalid when | The sound card or the receiver changes: the receive check runs again. The practice exercise stays complete |
| Radio | Practice cannot send. No transmit permission exists at this step |
| Today | TRAINING screen (`t` on and off). The practice band warns that the real station can still transmit under its own grants. F11 in practice warns (`src/screens/settings/practice-emcon.test.tsx`). Tutorial T02 "Practice with sample traffic" |
| Missing | The guided exercise with a completion record (#66). The receive check on one screen (#66). Proof that the exercise cannot transmit (#67) |

## Step 8. Examine the "ready" screen

This step holds the only key before step 10: the bench key.

| Item | Plan |
| --- | --- |
| Start condition | Step 7 is complete |
| The person sees and does | One list: identity, radio, sound card, channels, clock, practice, receive, and the transmit steps. Each line says "ready" or the reason why not. For a transmitter, in this order: (1) "The radio is off or on a dummy load": y. The screen starts the keying service and restarts the computer. (2) Dummy load: type `DUMMY LOAD`, then y. (3) Bench key: y. The radio sends a test tone into the dummy load for a few seconds. (4) "Did the radio key?": type `IT KEYED`, then y. The screen also starts the data transmitter program |
| Count | 4 decisions, about 6 keys, and the typed words |
| Complete when | Each line says "ready", or "receive only" |
| Proof | The keying service status and the core call `steps` |
| Stored | The step records of the keying service, and its key log. They stay after a restart |
| Most frequent problem | The radio does not key: wrong PTT line or wrong switch on the interface. The screen offers step 5 again |
| Also | The data transmitter program is off, and a later send blames the far station (station#121). The ready screen must show it here |
| Invalid when | The antenna setup changes (dummy load record void). The PTT line changes (PTT record void). The dummy load is cleared. The computer changes |
| Radio | **Can be keyed: the bench key only.** Locks: the dummy load record, the person's y at the station, radio silence (EMCON) off, and the keying service's own checks |
| Today | STEPS screen: DUMMY LOAD, FIRST ON AIR, ALE ANSWER. The bench key and the PTT line are in the engineering menu only (`tools/bench_steps.py`), and the record says that an agent saw them. `install.sh` prints terminal commands to start the keying service and `gale-appa-tx`. HEALTH and STATION show parts of the state |
| Missing | The ready screen (#66). Start of the keying service and data transmitter from the screen (no issue; station#121). Bench key and PTT confirmation on the operator screen, recorded as seen by the person (no issue). Proof that no other key can occur (#67) |

## Step 9. Select the other station and examine the test message

| Item | Plan |
| --- | --- |
| Start condition | The ready screen says "ready". A second station is on the bench, on a dummy load, and it knows this station's addresses |
| The person sees and does | Selects the other station from the address book, or enters its name, address and node address. The screen shows one test message with a new time in it: address, subject, text |
| Count | 2 decisions, 3 keys, and the typed addresses when the station is new |
| Complete when | The address and the message are on the screen |
| Proof | The core call `compose_check` says ready |
| Stored | The address book entry. The test message is made again after a restart, with a new time |
| Most frequent problem | The node address of the other station is missing, so the send fails later. The screen asks for it here (station#114) |
| Also | The other station does not answer calls: the person at that station turns ALE ANSWER on |
| Invalid when | The entry of the other station changes, or an earlier step becomes invalid |
| Radio | Cannot be keyed: a check writes nothing |
| Today | MSG-COMPOSE, the address book (BOOK), tutorial T04 "Send a routine message to one station" |
| Missing | The test message screen (#66). The other station's addresses in one place (station#114). A written setup of the second station (#68, #69) |

## Step 10. Confirm one transmission

| Item | Plan |
| --- | --- |
| Start condition | Step 9 is complete. The two radios are on dummy loads |
| The person sees and does | Presses Ctrl+Enter, which the screen shows. The screen shows what will be keyed, the address, the service and the text. The person presses y. The screen shows "queued", "sent", then "Delivered", or the failure and its reason |
| Count | 1 decision, 2 keys |
| Complete when | The other station shows the same text, and this station shows that the message arrived |
| Proof | The outbox state and the delivery report in the core, compared with the inbox of the second station |
| Stored | The message record in both stations. After a restart, the screen shows the state. It does not send again |
| Most frequent problem | No delivery: the link does not come up, or a program is off. The screen shows the true reason. The person corrects it and sends a new message with a new y |
| Also | "Sent" is shown but not the delivery report (web#11) |
| Invalid when | A new attempt is a new message. An old result does not count |
| Radio | **Can be keyed.** Locks: the y at the station (a mouse click is not a y), the step records, radio silence off, the service table and the channel |
| Today | MSG-COMPOSE asks "Send it?" after Ctrl+Enter. OUTBOX shows the states. The keying service refuses an on-air key without the PTT record and the "first on air" record. Tutorials T04 and T05 |
| Missing | A way to send on the bench without the "first on air" step (decision 1). The true failure reason (station#121, web#11). The completion screen (#66). The test with a second station (#68, #69) |

The test "a first message with fewer than 10 keys" (ROADMAP step 2 item 3) starts at the ready screen.
The plan above uses 5 keys, when the other station is in the address book: Enter to start the test
message, one arrow key and Enter for the station, Ctrl+Enter, and y. This is a planned count.

## The receive-only path

A station with no transmitter (a receiver only, or a radio with no transmit connection) does this:

| Step | Difference |
| --- | --- |
| 1 to 3 | None |
| 4 | The service address is optional. Without it the service is "LISTEN ONLY" |
| 5 | The person selects "No transmitter". No PTT line, no keying service |
| 6 | None |
| 7 | Practice as above. The receive check is required: a level, and one message heard when a sender is there |
| 8 | The screen says "ready, receive only". No dummy load step, no bench key |
| 9 and 10 | Not applicable. The setup is complete at step 8 |

A radio is never keyed on this path. A send is refused.

For an SDRplay receiver the person must supply the vendor file from SDRplay, on a second stick. The
licence does not let our stick hold it. Without the file the setup continues with no receiver, and
says so.

Today: the installer runs with no radio; the controller then holds no serial port and no sound device
(mARScom-station `docs/install-from-scratch.md`). Missing: the screen choice and the receive check
(#65, #66), and a test of this path (#68).

## Missing parts, in the order in which to build them

The order keeps the order of ROADMAP.md: parts of step 2 first, then stage 8. "Blocks" is the
operator step that cannot be complete without the part.

| # | Part | Blocks | Issue |
| --- | --- | --- | --- |
| 1 | Step numbers, the check of each step, the progress record, and what makes a check invalid | 1 to 10 | #61, #66 |
| 2 | Setup tool: all station values in plain words, with the install script's checks, and read-only device search | 4, 5 | #65 |
| 3 | Setup tool: encryption and module for each service; the ARS name | 4 | #65; name: no issue |
| 4 | Own and other station addresses, node address map and role channel rows from the setup | 6, 9, 10 | station#114 |
| 5 | Root changes from the screen, with no terminal (radio files, port rules, services) | 4, 5, 8 | no issue |
| 6 | Proof with a simulated radio and a key counter that setup and recovery cannot key | 3 to 9 | #67 |
| 7 | All files for the installation on the stick, with a list and check values | 1, 3 | #62 |
| 8 | Start from the stick, stick check, hardware and disk screens | 1, 2 | #63 |
| 9 | Installation that continues or goes back | 3 | #64 |
| 10 | Radio screen: model, ports, sound card, PTT line, "no transmitter" | 5 | #65, #66 |
| 11 | Channel, schedule and clock review, with time entry | 6 | #66; time entry: no issue |
| 12 | Guided practice exercise and receive check | 7 | #66 |
| 13 | Start of the keying service and data transmitter from the screen | 8, 10 | station#121; start: no issue |
| 14 | Bench key and PTT confirmation on the operator screen, recorded as seen by the person | 8 | no issue |
| 15 | Bench send permission for the first message (after decision 1) | 10 | no issue |
| 16 | Ready screen | 8 | #66 |
| 17 | Test message screen, send result and true failure reason | 9, 10 | #66, station#121, web#11 |
| 18 | Setup of the second bench station | 9, 10 | #68, #69 |
| 19 | All ten steps two times on a clean computer, simulated | all | #68 |
| 20 | Real tester on a bench | all | #69 |
| 21 | Short guide, with the start menu key, and the supported equipment list | 1, 5 | #70 |

## Decisions for Alex

A standard, an earlier ruling or a default answers the other questions. These two remain.

**Decision 1. How must the bench station permit the first message of step 10?** Today the keying
service refuses each message until the "first on air" step is done. That step also keys the radio, and
its words say that the radio is on its antenna.

- A. Add a bench permission: a message can be keyed while the dummy load is confirmed. "First on air"
  stays undone until a real antenna is used. (Recommended: only the bench key occurs before step 10,
  and "first on air" keeps its meaning.)
- B. The person does "first on air" into the dummy load in step 8, as a second bench key step. The
  screen words change.

**Decision 2. Must the disk of a member's station be encrypted?** An encrypted disk needs a password at
each start. The station then does nothing after a power loss until a person types it.

- A. The person selects at step 3, and "encrypted" is preselected. (Recommended: the screen explains
  the two effects.)
- B. Always encrypted.
- C. Never encrypted.

## Not known

- No time, memory or disk size was measured.
- Nothing shows that the setup tool, the stick or the ready screen work: they do not exist yet.
- The behaviour of each computer's start menu and secure start with our stick is not tested.
- How a member gets a STANAG 5066 node address is not written in a file that was read. The screen
  asks for it (proposal).
