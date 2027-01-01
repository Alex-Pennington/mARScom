# Install and recover a clean test computer

**Internal draft · Candidate 12 · No radio · Clean installation only**

The [PR1 guide](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/05-guide.md) supplies the questions and fictitious values. Use its steps 1–4 once, with the checks below. Do not upgrade an existing installation. Use a spare computer with a tested restoration plan. Check that the station window can open at least 1280 pixels wide before installation. Use another computer if it cannot. Keep the network connected for installation.

## Check before the installer starts

The [PR1 version page](https://github.com/Alex-Pennington/mARScom/blob/pr1/PR1.md#install-pr1) gives the exact commands for step 2. **Stop after the two lines that show the commits. Do not start the installer on the PR1 version page.** Compare both lines with the full values here, in order. Run the dry run below before step 3.

| Command in the installer folder | Expected output |
| --- | --- |
| `git rev-parse HEAD` | `9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920` |
| `printenv MARSCOM_INDEX_REF` | `495d6b6b2aac39693c8adc2c61086a4046cfc9fc` |

A failed checkout may leave the folder on another revision. A new terminal loses the export. If either line is wrong or absent, stop before installation and record the discrepancy. The first installation can select main when the export is missing.

After step 2, in the same folder and terminal, check the computer once before step 3.

```sh
scripts/install.sh --guided --dry-run --screen none
```

This preliminary check cannot establish the selected index. If it succeeds, continue with step 3 of the guide. Select Local browser and No transmitter. The guided installer asks for permission before checking version compatibility. The C12 installer can refuse a conflicting version list. Compatible files can still belong to another revision. Keep both manual checks.

**If the screen says REFUSED, stop this attempt.** Record the message and both versions. Do not follow suggested update commands. Record any correction as help in a separate attempt. A progress message means the installer is still working. Stay nearby in case the system asks for the password again. Never enter the password in the report. A failed stage ends the attempt, even when retry is offered.

## Check after the setup

Complete V1 after step 4 and **before the first restart**. Return to the original installer folder. Run these lines individually.

```sh
git rev-parse HEAD
git -C ~/.local/share/marscom-install/src/mARScom rev-parse HEAD
scripts/install.sh --verify
```

Compare the first two outputs with the installer and index above. The third should report **Verify: the installed files and units match the record.** Verification compares local records. It cannot replace either version check. Stop if anything is missing or different. Mark V1 in [the extra rows](REPORT-ROWS.txt).

## Restart and edit

Follow steps 5 and 6 of the guide. Run all **four** read-only commands in step 5 after restart, after the edit and again after the second restart. Read the current result after **Check now**. The address must change from TESTA to TESTZ. NEXT remains and FAR disappears.

- After removing a node, press Enter again to return to YOUR VALUES. After removing a contact, return to YOUR VALUES the same way. Check that the review lists both removals.
- The desktop setup window should stay open after the edit. Read and record its last message without private details, then press Enter to close it. Record an early close as a difference. Verify the result with all four checks before restarting.
- If the status strip says **health warn**, record the health text. The initial 3 GiB free-space check and the warning about recording below 10 GB refer to different things. Follow [known limits](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/04-limits.md) for the storage notice and the startup controller message on a station with no radio. Record the latter even if it clears. Stop for an unexplained failed check.

## What changes

The normal user needs sudo access. Keep the desktop, the installer folder and the local browser. ModemManager is disabled, so avoid a computer that depends on cellular access. The time service changes to chrony. Programs, local records, startup services, station tables and storage can remain after the test. System packages and source downloads need internet access. Only after installation and the practice checks should you disconnect the network for D1–D4.

## How to get the computer back

Before starting, prepare a full disk image or a repeatable clean system installation for the spare computer. Verify recovery access and keep reports and backups on another device. If you cannot restore the computer, do not begin.

Save sanitized results first. Use the agreed restoration process and verify that the original system starts. Record the outcome in R1, including a failed or blocked restoration. There is no single removal command. Undoing desktop changes leaves ModemManager masked. Rebuilding a station does not restore the old system.

## Evidence

The [C12 clean installation](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8272505860) passed on a virtual Mint 22.3 computer without a radio. A program entered the steps. This result covers the final installer and index, through the first restart and step 5. It did not cover step 6 or the second restart.

The [earlier rehearsal](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8260258883) found a silent mismatch when the export was omitted. C12 retains a [version check](https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh). These instructions have not been walked by a person on a physical computer.
