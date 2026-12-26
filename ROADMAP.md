# Roadmap of the mARScom appliance

**Date: 2026-12-26.** This is the current roadmap. It replaces all earlier roadmaps, which are only history now:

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

## Step 2. Complete the open conditions

1. Add the encryption that Alex specified.
2. Change the name of the amateur service to ARS.
3. Make the idle CPU notice use its limits file.
4. Send a first message on a real station with fewer than 10 keys.
5. Correct the ACP 126 documents. They do not agree.
6. Do the two STANAG 4415 interference tests at 75 bps.
7. Do the JITC scan test for ALE on a station.
8. Complete the framework for the tutorials.
9. Install the appliance on the computer of a real tester.
10. Update the leadership brief and the proofs page.
11. Alex examines all the screens at the station.

**Complete when:** each condition has a test result in the repo.

## Step 3. Decide if the appliance is ready

1. Do the audit of 2026-12-14 again.
2. Repair each fault that the audit finds.
3. Alex decides if the appliance is ready.

**Complete when:** Alex says "ready".

## Step 4. Make the computer for a member (stage 8)

1. Make the system image.
2. Make the first start operate from a USB stick, without a terminal command.
3. Test the installation, the upgrade and the rollback.
4. Examine the licences.
5. Specify the minimum memory.
6. Offer only the radios that were tested on real hardware.

**Complete when:** a new computer becomes a station from the image and the USB stick only.

## Step 5. Make the tutorials (stage 9)

1. Write one tutorial for each operator task.
2. Test each tutorial on a real station.

**Complete when:** each operator task has a tested tutorial.

## Later

1. Send MARS messages on the air, after the frequency allocation.
2. Send a message through a third station.

## Work that does not stop this roadmap

1. Modem failures that a weak radio link causes.
2. Modes D8 and D9.
3. The tuner.
4. The power plan.
