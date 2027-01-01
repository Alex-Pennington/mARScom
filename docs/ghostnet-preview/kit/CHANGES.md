# Changes

## ghostnet-preview-c12-draft-1

- Replaces ghostnet-preview-c11-draft-3. PR1 25b13a6a uses installer 9dcfd5e7 and index 495d6b6b.
- Requires a window at least 1280 pixels wide and records the setup result before Enter closes the window.
- C12 queues a request in full or queues nothing. Any live queue change still ends practice.
- The automated clean installation reached step 5. The human walk and review of 37 guide cards remain open.
- The local guide ends the attempt on a version refusal, even where upstream allows a retry.

## ghostnet-preview-c11-draft-3

- Replaces ghostnet-preview-c11-draft-2. The C11 installer and index are unchanged.
- Limits this preview to Mint 22.3 and identifies the version table to use in place of an invitation.
- Pauses before the installer for the dry run and checks for reconnection after sign-in at D3.
- Uses only test-card calls and addresses in reports. A different result is FAIL. A check that cannot run is BLOCKED.
- Refreshes PR1 to 31857ea1 for the check results and the partial queue warning. The preview still stops on a live queue change.

## ghostnet-preview-c11-draft-2

- Replaces ghostnet-preview-c11-draft-1. The C11 installer and index are unchanged.
- Records the automated clean installation separately from the pending human walkthrough.
- Both reporting links now open the C11 instructions locally. The start page previously linked to an older report.
- Includes the PR1 warning about partial queueing. The preview omits the update page and its links. A version refusal ends this attempt.

## ghostnet-preview-c11-draft-1

- Replaces ghostnet-preview-c10-draft-3 for internal review. Keep prior evidence tied to its original build.
- Uses the C11 installer and index. The release file comparison is in [#130](https://github.com/Alex-Pennington/mARScom/issues/130). Only clean installs are covered.
- Incorporates the observations from [#137](https://github.com/Alex-Pennington/mARScom/issues/137) and [#138](https://github.com/Alex-Pennington/mARScom/issues/138), including the version guard, four checks, editor behavior, duplicate handling and practice badge.
- Tracks PR1 papers, preview papers and the kit builder at separate commits. No C11 human walk has been recorded.

## ghostnet-preview-c10-draft-3

For candidate 10. It replaces draft 2. The PR1 papers were corrected (mARScom#153): which radio models have the mark "not
tested on a real radio", and no update to a later version in this test. The two commits to install are the same.

## ghostnet-preview-c10-draft-2

For candidate 10. It replaces draft 1, which was only for the internal check. Corrections from that check:

- Start page: the version check comes before the first restart. The report leaves the computer before the restoration.
  The PR1 guide is marked as not walked.
- Practice card: Esc two times, the key for the OUTBOX, 10 seconds for the band, one rule for the cable-out steps,
  and the start screen before D2.
- Address data: other invented addresses, which do not have the form of a call sign.
- The check program finds a wrong commit or a branch name in a command, a wrong version table and old version names.

## ghostnet-preview-c10-draft-1

First kit, for candidate 10.

Against the first drafts of the papers:

- Practice card: in practice the status strip shows the radio silence of the practice copy, which starts **off**. The
  old stop rule would have stopped each correct run. The band under the title bar tells about the real station.
- Practice card: practice traffic is off after a restart. The card now expects this.
- Practice card: the words of the refused send are named. Steps D1 to D4 with the network cable out are new.
- Report: the extra rows are in one file. There is no second form.
- Installation: no update steps, because of mARScom-station#170.
- Address data: a duplicate name or address in the address book file is marked as not tested.

Open: the walk, a private way to return reports, a licence for the papers, and the decision of Alex.
