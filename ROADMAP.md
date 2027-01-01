# Roadmap of the mARScom appliance

**Date: 2026-12-30.** This is the current roadmap. It replaces all earlier roadmaps, which are only history now:

- `ROADMAP.md`, `push_to_phase_8.md` and the audit of 2026-12-14 in the archived parent project
- the roadmaps of 2026-12-22 on the `pool/` branches of this repo
- the roadmap text in issue #20

The rulings of Alex in those documents stay in force.

To change the roadmap, change this file and its date.

**Goal:** One computer is a complete MARS radio station. The operator turns it on, and the terminal is ready.

**Position:** Stages 0 to 7 are complete. Stage 8 starts when Alex says that the appliance is ready. Steps 1 to 3 prepare for that decision.

## Step 1. Test the rebuilt stations

1. Make sure that the full station test (menu choice 6) operates with the new installation.
2. Do the full station test on Gangleri and Har.
3. Repair each fault that the test finds.

**Complete when:** the full test passes on the two stations.

**Result: complete, 2026-12-27.** All 22 station steps passed in one run on Gangleri and Har, and T0 and T1 passed before
it. Version: index `c5f4757`, mARScom-station `2abce2e`. Not in this test: MELPe voice (it is not installed), the first
message after a restart (a person must type the disk password), and the payload modes other than 600S, 75S, 75L and
1200S (the test `mode-matrix` does them).

## Step 2. Complete the open conditions

**Tested version: candidate 12, 2027-01-01.** Index `495d6b6`, station tree commit `8d4f53b`. T0 passed. T1 passed. The new
setups of Gangleri and Har passed. T6 passed at its first run: all 27 station steps in one run on Gangleri and Har, into dummy
loads. After T6, Gangleri was restarted and sent the first message: 11 keys, and Har had the exact text.
`run_record.py verify` passes for the T0, T1, T6 and first message runs. It was the only freeze.

New in candidate 12:
- A request that puts several messages in the queue puts all of them there, or none (mARScom-network #30). In candidates
  10 and 11, some messages of a failed request could stay in the queue and go out later.
- The screen says the reason before "Send it?" when the PTT line step or FIRST ON AIR is missing, with the place that
  corrects it (mARScom-web #59). A long refusal wraps in the window.
- The setting "Key by CAT command" is gone. A stored yes is read as no (mARScom-apps #68).
- The screen shows a list of its keys (mARScom-web #62).
- 37 guide cards are new (mARScom-apps #67), and EMCON, RESENDS and MSG-OUTBOX are corrected. No person has read the
  cards. The three corrections are not part of the set that Alex approved.
- The content check of 110A also examines the last bits of a message (mARScom-modem #96 and #97).
- Station Setup: its window from the desktop menu stays open, and its texts after a transmit test are true
  (mARScom-station #171, #172, #173 and #175).
- FIRST ON AIR permits a dummy load or the antenna. On an antenna, the operator is responsible for a free channel that he
  is permitted to use.
- The unit group has a name, `harness.py run units`, and says which tests did not run and why (mARScom-harness #52).

An update from candidate 11 and a clean installation were made on virtual computers with Linux Mint 22.3 and a simulated
radio, on the third of six joins. The values, the contacts and a waiting message stayed. When the person forgets the line
for the new station folder or the line for the version list, the installer of candidate 11 stops and changes nothing.

The unit group ran before the freeze: 28 of 29 targets passed, one of them after its test was corrected. One target is not
complete, because one of its files needs a checkout of the cluster project.

Not in this test: MELPe voice (it is not installed), the payload modes other than 600S, 75S, 75L and 1200S, a first
message on a real station with EMCON released before, a complete Station Setup on a computer with a real radio, a radio
with separate adapters for control and PTT, the 29 radio models, Ubuntu 24.04, and an installation with a monitor. The page
needs a window of 1280 pixels. Open: mARScom-station #165, mARScom-apps #59, #60 and #63, mARScom-web #50, #54 and #65.

The version before it is candidate 11, 2026-12-31.

**Candidate 11, 2026-12-31.** Index `e146bd3`, station tree commit `f65d8a2`. T0 passed (32 checks passed, 1
skipped: there is no lint configuration). T1 passed (39 checks). The new setups of Gangleri and Har passed. T6 passed at
its first run: all 27 station steps in one run on Gangleri and Har, into dummy loads. After T6, Gangleri was restarted
and sent the first message: 11 keys, and Har had the exact text. `run_record.py verify` passes for the T0, T1, T6 and
first message runs. It was the only freeze.

New in candidate 11:
- EMCON also ends the ARQ links, the ALE links and the waiting calls that the station itself started (mARScom-station
  #160 and #168).
- A resend and a round trip ask with a question that the core holds. A yes to an old question sends nothing
  (mARScom-apps #58).
- The PTT line has one place, in Station Setup. A "no" to the question about the TX light takes the PTT line step back,
  and the station does not send until the test is good (mARScom-station #164). After T6 this was
  proved on the radio of Gangleri: one tone, then "no", and the step was gone. The step was then made again.
- The installer shows that it still works (mARScom-station #169). It stops before any change when the station folder and
  the version list are of two versions (mARScom-station #170). `docs/operator-setup.md` there has "Update a station".
- The guide cards EMCON and MSG-SENDING are correct now: a message that has its y goes out when EMCON is turned off.
- An installation no longer stops because of the time of day (mARScom-apps #69).

A clean installation and an update from candidate 10 were made on virtual computers with Linux Mint 22.3 and a simulated
radio, on the join before the last one. The values, the contacts and a waiting message stayed.

The group of small tests ("unit") is in none of T0, T1 and T6. Its first complete run, before this freeze, found five
groups with failures: three old tests, one new test that was not complete, and one program fault without an effect on
messages. All are corrected. One test did not run, because it needs a checkout of the cluster project. The group runs
before each freeze now (mARScom-harness #52).

Not in this test: MELPe voice (it is not installed), the payload modes other than 600S, 75S, 75L and 1200S, a first
message on a real station with EMCON released before, a complete Station Setup on a computer with a real radio, a radio
with separate adapters for control and PTT, the 29 radio models, Ubuntu 24.04, and an installation with a monitor. Open: mARScom-station #165, #171, #172 and #173, mARScom-apps #59, #60,
#63 and #68, mARScom-web #50, #54 and #59.

The version before it is candidate 10, 2026-12-30.

**Candidate 10, 2026-12-30.** Index `0b5a634`, station tree commit `3237e02`. T0 passed (32 checks passed, 1
skipped: there is no lint configuration). T1 passed (39 checks). The new setups of Gangleri and Har passed. T6 passed at
its first run: all 27 station steps in one run on Gangleri and Har, into dummy loads. After T6, Gangleri was restarted
and sent the first message: 11 keys, and Har had the exact text. `run_record.py verify` passes for the T0, T1, T6 and
first message runs. It was the only freeze.

New in candidate 10:
- One setup program, Station Setup, that an operator runs on the computer: a check of the computer first, the questions,
  the installation, and one list for later changes (#111). A stopped installation does not report success.
- Station Setup can test the transmitter: a tone of 5 seconds into the dummy load, and a question about the TX light
  (Alex, 2026-12-30). On the radio of Gangleri the tone was sent one time after Y, and not after Enter alone. The TX
  light was not looked at in that test.
- The practice mode starts on a station with each mix of services. It only checks a message and does not send it.
- 29 more radio models, each with the mark "not tested on a real radio" (mARScom-station #163). Alex permits them for the
  alpha test (2026-12-30).
- Seven corrected cards of the guide (mARScom-apps #61).

Station Setup was used on a clean virtual computer with Linux Mint 22.3 and a simulated radio, also after a restart. The
setups of Gangleri and Har use their approved station files, not Station Setup.

Not in this test: MELPe voice (it is not installed), the payload modes other than 600S, 75S, 75L and 1200S, a first
message on a real station with EMCON released before, a complete Station Setup on a computer with a real radio, a radio
with separate adapters for control and PTT, the 29 radio models, Ubuntu 24.04, and an installation with a monitor. Open:
mARScom-station #160, #164 and #165, mARScom-apps #58, #59, #60 and #63, mARScom-web #50 and #54.

The version before it is candidate 9, 2026-12-30.

**Candidate 9, 2026-12-30.** Index `d3aa32f`, station tree commit `3ddb525`. T0 passed (32 checks passed, 1
skipped: there is no lint configuration). T1 passed (39 checks). The new setups of Gangleri and Har passed. T6 passed at
its first run: all 27 station steps in one run on Gangleri and Har, into dummy loads. After T6, Gangleri was restarted
and sent the first message: 11 keys, and Har had the exact text. `run_record.py verify` passes for the T0, T6 and first
message runs. It was the only freeze.

New in candidate 9:
- EMCON ends each open confirmation. A confirmation from before EMCON is refused after the release (mARScom-network #26).
- No received message is lost while another program holds the message database. The orders of EMCON go out first, and
  the operator sees a line when a write waits (mARScom-network #27). A live message that still waits when the core stops
  is lost.
- The setup faults mARScom-station #155, #156, #158 and #159 are corrected. #159 is proved in tests only: no setup of this
  candidate was left unfinished on a station.
- The guided setup refuses a station call that the message rules cannot send (mARScom-apps #57).
- More tests that an installation, a setup and a recovery key no radio: see item 12.

Known limit: on a slow computer the installation can stop at the core tests, and the computer then has no station. A run
with a limited processor passed one time and failed one time (#111). Three tests are corrected for the next candidate.
Alex ruled on 2026-12-30 not to simulate slow computers. Testers find on real computers what conforms.

Not in this test: MELPe voice (it is not installed), the payload modes other than 600S, 75S, 75L and 1200S, a first
message on a real station with EMCON released before, and a power loss during a setup. Open: mARScom-station #160,
mARScom-apps #58, #59 and #60, mARScom-web #50 and #54.

The version before it is candidate 8, 2026-12-30.

**Candidate 8, 2026-12-30.** Index `026e613`, station tree commit `f5ffd46`. T0 passed (32 checks passed, 1
skipped: there is no lint configuration). T1 passed (39 checks). The new setups of Gangleri and Har passed. T6 passed at
its second run: all 27 station steps in one run on Gangleri and Har, into dummy loads. After T6, Gangleri was restarted
and sent the first message: 11 keys, and Har had the exact text. `run_record.py verify` passes for all four runs.

New in candidate 8:
- The INBOX marks the text of a live burst when its content check ends. The text comes first and is not held (Alex,
  2026-12-29). The mark was read on both stations. For the first message it came 6 seconds after the text, with all 391
  bytes verified. In T6, one message of 1943 bytes on Gangleri has the mark "part", with 810 bytes verified.
- The port that keys the radio can be on a second USB adapter (mARScom-station #154). Tested without that hardware.
- A broken or stalled download ends with a message, and the same command completes the setup (mARScom-station #131).
  Measured on virtual machines: see `docs/installation-needs.md`, section 8.
- A test record stays complete after later runs in the same place (mARScom-harness #47).

The first run of T6 failed in the setup of Gangleri. The check of the station screen failed although the screen worked
(mARScom-station #158). The next setup then gave a wrong alarm, "transmit is not locked" (mARScom-station #159). Nothing was
loosened. The same command then passed. Both faults are in candidate 7 too.

Four freezes before it were not accepted: `34e5a82` failed in T0 (a browser test used a word of the test language).
`c155948` passed T0 and T1, but a stalled package download could wait without end. `8f6435b` failed in T0 (a race in a
browser test). `7b188d7` had an incorrect comment.

Not in this test: MELPe voice (it is not installed), the payload modes other than 600S, 75S, 75L and 1200S, a first
message on a real station with EMCON released before, and a power loss during a download. Known failures: mARScom-web #50.
The faults mARScom-station #155, #156, #158 and #159 are corrected in candidate 9.

The version before it is candidate 7, 2026-12-29.

**Candidate 7, 2026-12-29.** Index `ccae877`, station tree commit `f903d64`. T0 passed (32 checks passed, 1
skipped: there is no lint configuration). T1 passed. The new setups of Gangleri and Har passed. T6 passed: all station
steps in one run on Gangleri and Har, into dummy loads. After T6, Gangleri was restarted and sent the first message.
`run_record.py verify` passes for the T0, T1 and first message runs. For the T6 run it reports 130 of 132 files: the later
run overwrote two files of an earlier check (mARScom-harness #47).

New in candidate 7:
- The programs that key the radio start with the computer after the yes of a person (Alex, 2026-12-29). Each start is
  in EMCON. Proved on Gangleri with real restarts.
- A short name from the address book in To becomes the call of the station before the heading is made.
- The test of the first message passes only when the other station has the exact text. It passed: 11 keys after the
  restart, and Har had the message about 10 seconds after it was made.
- The screen shows the state of the keyer itself.
- The repair of the memory fault at 75 bps (mARScom-modem PR 93). The new features of mARScom-modem PR 90 and 91 are off.
- The assembly stops when an old file stands in place of a new one.

Four freezes before it were not accepted: `fa2a557` failed in T0 (old review lists), `77d66d8` in T1 (modem files missing
from the file list), and `5381be6` in the setup of Gangleri. `4e9770a` was stopped for a second setup fault: the choice
"Make the station ready to transmit" failed on Mint. Candidate 6 has that fault too.

Not in this test: MELPe voice (it is not installed), the payload modes other than 600S, 75S, 75L and 1200S, and a first
message on a real station with EMCON released before. The screen of the sender shows "sent", without a receipt. Known
failures: mARScom-web #45 and #50, mARScom-harness #43. Open findings on the content check of a live burst:
mARScom-station #151 and #152, mARScom-web #52.

The version before it is candidate 6, 2026-12-29.

**Candidate 6, 2026-12-29.** Index `8379cdd`, station tree commit `8ff636c`. T0 passed (32 checks passed, 1
skipped: there is no lint configuration). T1 passed. The new setups of Gangleri and Har passed. T6 passed: all 27 station
steps in one run on Gangleri and Har, into dummy loads. `run_record.py verify` passes for the T0, T1 and T6 runs.

New in candidate 6:
- Each start of a station is in EMCON (radio silence). The release shows the messages that wait and the automatic modes,
  and asks yes or no (Alex, 2026-12-28). T6 proved on both stations that nothing is keyed before the release.
- The guided setup for the station files (item 9). It was used on a clean computer without a radio. The setups of Gangleri
  and Har use their approved station files, not the guided setup.

Three freezes before it failed: `cef6320` in its candidate checks, `493d374` in T1, and `764e17d` in the setup of both
stations. In each, an older step expected a station without EMCON or a file list was not complete.

Not in this test: the first message after a restart, MELPe voice (it is not installed), and the payload modes other than
600S, 75S, 75L and 1200S. The repair of a memory fault at 75 bps (mARScom-modem PR 93) is not in it. It goes in the next
candidate (Alex, 2026-12-28). Known failures: mARScom-web #45, mARScom-harness #43. Not tested: mARScom-apps #52.

The version before it is candidate 5, 2026-12-28.

**Candidate 5, 2026-12-28.** Index `58bfa75`, station tree commit `9acbabf`. T0 passed (32 checks passed, 1
skipped: there is no lint configuration). T1 passed. The new setups of Gangleri and Har passed. T6 passed: all 27 station
steps in one run on Gangleri and Har, into dummy loads. `run_record.py verify` passes for the T0, T1 and T6 runs.

New in candidate 5:
- ARS has its own message forms: ACP 126 and ACP 127 with amateur calls, files, chat, QSL receipt, service messages, free
  text and plain text. The MARS report forms and the marking `UNCLAS FOUO` are only in the MARS module.
- ARS encryption uses the published all-zero key. Encryption is off in the service file that we distribute.
- The screen shows a TX indicator next to INCOMING. It shows the order to key.
- The RLSU listen reads a channel as occupied on three blocks above the limit, not on one (mARScom-link PR 23). The T6 run
  of the freeze before this one failed on that step.

Not in this test: ARS encrypted text on the air, MELPe voice (it is not installed), the first message after a restart, and
the payload modes other than 600S, 75S, 75L and 1200S. The TX indicator was read from its source on the two stations in
the freeze before this one, not from the picture of the screen. Detection of BW0 calls at -9 dB and -6 dB does not meet
MIL-STD-188-141B table C-II, before or after this change (mARScom-link #24).

The version before it is candidate 4, 2026-12-27: index `3daf0aa`, station tree commit `9df505a`. It passed the tests of
that date.

1. Change the name of the amateur service to ARS. Complete: the T6 run of candidate 3 read the name on both stations.
2. Make the idle CPU notice use its limits file. The setup of candidate 3 installed the file on both stations. No
   station test of the notice itself exists.
3. Send a first message on a real station with the fewest steps possible. That number is not known yet (Alex,
   2026-12-28). Two limits show if the count grows. They are not the goal:
   - After a restart, the station is in EMCON (radio silence). The message takes at most 11 keys, with the release of
     EMCON counted.
   - With EMCON released before, the message takes fewer than 10 keys.
   Both confirmations stay: the release of EMCON, and the send. The other station must receive the exact message. With
   a simulated station the counts are 11 and 9. On a real station the first limit is proved: candidates 7 to 10, 11 keys,
   exact text at the other station. The second is open there.
4. Correct the ACP 126 documents. Complete: mARScom-apps PR 27.
5. Do the two STANAG 4415 interference tests at 75 bps. Complete: mARScom-modem PR 86, 2026-12-26. The voice test meets
   the limit with a synthetic voice. The test with a second, stronger 75 bps signal does not meet it: 11 of 2000 messages
   are lost.
6. Do the JITC scan test for ALE on a station.
7. Complete the framework for the tutorials. Complete: mARScom-tutorials PR 5, 2026-12-27. A command on our computers
   finds help pages and lessons that are old or have an incorrect key. No person has examined the Simplified Technical
   English texts.
8. Make the service modules:
   - The program that we distribute, with its own PN cipher module, follows the ACP standards as written.
   - A module for a service has two optional parts: the message form, with its digest, and the cipher.
   - The message form part reads a message and gives its kind, its fields and the digest result. It also writes a
     message from the fields.
   - The service file names the module. An agency adds its own module. A private module does not go into these repos.
   - All deviations that come from the MSC program or from MARS practice move into the module of the MARS service. The
     MARS messages on the air stay the same.
   - ARS has its own module: its message adapter together with its encryption (Alex, 2026-12-27). Complete: candidate 5.
   - Open: the program loads a module from outside its own source. This is a milestone of its own after candidate 5
     (Alex, 2026-12-27). The MARS messages must stay the same, byte for byte. Item 8 stays open until this is proven.
   - A service with no module sends the ACP form only.
9. Make the setup tool for the station files:
   - The tool installs the module that the service file names.
   - The tool asks for each value in plain words and explains it.
   - The tool finds the radio, the sound card and the ports where possible.
   - The tool sets up each service, with encryption on or off. It explains the effect and the responsibility of the
     operator. The person confirms with Y.
   - The tool examines the values with the same checks as the install script, and writes the station files.
   - Encryption stays in the service file. The operator does not change it during operation, and SETTINGS does not show it.
   - The software names no law of a country as the reason for a setting.
   - The tool uses the checks that the install script has now. There is no second set of checks (#65).
   - The tool only reads when it looks for the radio, the sound card and the ports. If it finds more than one, the
     person selects (#65).
   - A missing device, an incorrect value or a radio that is not supported gives a message that tells the person what
     to do. It cannot permit transmission (#65).
   - No identity of another station is in the tool or in its files (#65).
10. Make a list of what the installation needs (#60). The list is complete: `docs/installation-needs.md`. The test
    installation is done in part. Candidate 7 was installed on a clean virtual computer with Linux Mint 22.3, without a
    screen and without a radio (mARScom-station #144; `docs/installation-needs.md`, section 8). Candidate 10 was installed
    there with Station Setup and a simulated radio, and candidates 11 and 12 also as an update. Open: an installation
    with a monitor, a receiver, a transmitter on a Pi, no network, and one by an operator who gets no help. The list has:
    - each file that the install script gets from the network, and what the network must supply
    - each value that applies only to Gangleri or Har
    - each part of the old member USB stick and of the image builder: use it again, or remove it
    - a test installation on a clean computer that is not a station
11. Write the plan of the ten operator steps, from the USB stick to the first message (#61). Complete:
    `docs/ten-steps.md`. For each step, the plan
    gives the start condition, the action, the sign that it is complete, and how to recover. The section "The ten
    operator steps" below is the first version.
12. Prove that the installation, the setup and the recovery cannot key a radio (#67). A simulated radio counts each key
    order. The count must be zero, also after a restart, a cancelled step, an incorrect value or an unplugged cable.
    Complete with a simulated radio: mARScom-station PR 125, and candidate 9 for radio silence (EMCON), the undo of a
    setup, a lost answer, a repeated setup, and a transmit port that goes and returns. The check `unit:keying-chain` does
    this with the real station programs. The test cannot see the short pulse that a real serial port can give when a
    program opens it. Thus the setup asks first for a dummy load or for a radio that is off. The setup tool must keep
    this step.
13. Make the install script complete when an operator runs it alone (mARScom-station #114 and #5). Also:
    - A broken download must not leave the computer without a station (mARScom-station #131). In candidate 8 a new setup
      keeps the old station. In candidate 9 a normal update downloads all sources before it changes one (#155 there).
    - One installer that an operator can run locally, with a check of the computer first, a setup that starts by itself
      and one editor for later changes (#111, parts 2 to 6). It is in candidate 10.
    - The programs that key the radio start with the computer. The setup tool does this once, with the dummy load question
      first. Complete: candidate 7. For T6, see mARScom-harness #30.
14. Install the appliance on the computer of a real tester, with the setup tool.
15. Update the brief and the proofs page.
16. Alex examines all the screens at the station.

**Complete when:** each condition has a test result in the repo.

## Step 3. Decide if the appliance is ready

1. Do the audit of 2026-12-14 again.
2. Repair each fault that the audit finds.
3. Alex decides if the appliance is ready.

**Complete when:** Alex says "ready".

## Step 4. Make the computer for a member (stage 8)

1. Make the system image.
2. Put all that the installation needs on the USB stick (#62):
   - The installation operates with no network. It uses the same install script.
   - The stick has a list of its contents, with version, size, licence and check value.
   - Two builds from the same versions give the same contents.
   - A damaged or missing file stops the installation before it writes to the computer.
   - Private modules, MELPe, station identities and secrets are not on the stick.
3. Make the first start operate from a USB stick, with the setup tool and without a terminal command (#63):
   - The person can stop before anything is written.
   - The person selects the disk and confirms the loss of its data. The USB stick and the other disks stay unchanged.
4. Test the installation, the upgrade and the rollback (#64):
   - An installation that stops can continue or go back.
   - The records, the settings and the identity of the station stay.
   - After a restart, the station does not send by itself, and an old permission to send is not valid.
5. Make the ten operator steps on the screen, with the keyboard only (#66):
   - The person can stop, restart the computer, and continue at the correct step.
   - A changed device causes its check to run again.
   - A computer without a transmitter completes as a receive-only station.
   - The practice exercise cannot transmit.
6. Do all the ten steps two times on a clean computer, with no network, a simulated radio and a simulated second station
   (#68).
7. Do the ten steps with a real tester who gets no help. The first message goes to a second station on the bench, on
   dummy loads (#69).
8. Make the short guide for these steps, and the list of the supported equipment (#70).
9. Examine the licences.
10. Specify the minimum memory.
11. Offer only the radios that were tested on real hardware. For the alpha test, Station Setup also offers radios that
    were not tested, with a mark (Alex, 2026-12-30).

**Complete when:** a new computer becomes a station from the image and the USB stick only.

## Step 5. Make the tutorials (stage 9)

1. Write one tutorial for each operator task.
2. Test each tutorial on a real station.

**Complete when:** each operator task has a tested tutorial.

## The ten operator steps

This is the first version. Issue #61 makes it final. The numbers in brackets are issues in this repo; #59 lists them.

| Step | What the person does | The step is complete when |
|---|---|---|
| 1 | Starts the computer from the USB stick | The setup opens, and the check of the stick passes |
| 2 | Examines the hardware and selects the disk | The other disks are protected |
| 3 | Confirms the installation and restarts | The computer starts without the stick, and cannot transmit |
| 4 | Enters the station identity and the service | The values pass the checks |
| 5 | Confirms the radio, the control port and the sound card | The screen shows what the station can do, or "receive only" |
| 6 | Examines the channels, the schedule and the clock | The screen and the radio control agree |
| 7 | Does the practice exercise and the receive checks | The exercise is complete, and nothing was transmitted |
| 8 | Examines the "ready" screen | The station is ready, or the screen gives the reason why not |
| 9 | Selects the other station and examines the test message | The address and the message are on the screen |
| 10 | Confirms one transmission | The other station confirms the same message, or the screen shows the failure |

The test "a first message with the fewest steps" (step 2, item 3) starts at the "ready" screen. It is a different
measurement.

## Later

1. After the first version is released: a member at home sends the first message to a real station on the air, and that
   station confirms it (Alex, 2026-12-27). This needs an antenna, a permitted frequency and a station that is always on.
   Until then, steps 9 and 10 are done on a bench with a second station.
2. Send MARS messages on the air, after the frequency allocation.
3. Send a message through a third station.

## Work that does not stop this roadmap

1. Modem failures that a weak radio link causes.
2. Modes D8 and D9.
3. The tuner.
4. The power plan.
