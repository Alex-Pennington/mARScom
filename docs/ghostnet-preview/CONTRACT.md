# Evaluator contract for the GhostNet technical preview

**Draft for review · 31 December 2026 · Internal · Distribution on hold · [mARScom#132](https://github.com/Alex-Pennington/mARScom/issues/132)**

This page says what an evaluator needs, what the project claims and what it does not claim. It adds nothing to the
PR1 papers and copies nothing from them. Where a PR1 paper has the answer, this page gives the link. If a line here
and a PR1 paper disagree, the PR1 paper is right and this page has a fault.

This page is not an invitation. It does not authorize operation, distribution or a contact with GhostNet. Alex decides
if and to whom a preview goes.

## The version

One version only: candidate 10. The links on this page go to one fixed commit of branch `pr1`. The two exact commits and the installation text are in
[PR1.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/PR1.md#install-pr1). The comparison of the release
files is in [mARScom#130](https://github.com/Alex-Pennington/mARScom/issues/130#issuecomment-8249600463). A result
belongs to the version that gave it. Do not join results of two versions.

## Start, materials, success, limits, stop

| Subject | The PR1 paper that decides it | What the preview adds |
| --- | --- | --- |
| Starting configuration: spare x86-64 computer, Linux Mint 22.3, local browser, ARS, No transmitter, no radio connected | [03-support.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/03-support.md), [01-brief.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/01-brief.md) | Mint 22.3 only for the first run. Ubuntu 24.04 is accepted by the installer and not tested |
| Materials: backup, the two commits, the guide, the report form, a private way to return the form | [03-support.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/03-support.md) | A plan to set the computer up again after the test |
| Steps | [05-guide.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/05-guide.md) | A disconnected session and a practice check, after the last step of the guide. See the [practice card](PRACTICE.md) |
| Success: each step of the guide has the expected value before and after both restarts, without help | [05-guide.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/05-guide.md), step 5 table, and [06-report.txt](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/06-report.txt) | A run with help is counted apart. A stop is a result |
| Limits | [04-limits.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/04-limits.md) | No update steps: candidate 10 can join two versions and report success ([mARScom-station#170](https://github.com/Alex-Pennington/mARScom-station/issues/170)) |
| Stop rules: radio silence off, a send question, a radio found, a transmit lock warning, a failed stage, a wrong commit | [04-limits.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/04-limits.md), [05-guide.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/05-guide.md) | A step that does not work with the network cable out is a result: write it down and go on, if no stop rule applies |

## What the installer changes on the computer

An evaluator must know this before the start. Each line was read in
[install.sh](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/scripts/install.sh)
at the pinned commit; nobody ran it for this page.

- It accepts Linux Mint 22.3 and Ubuntu 24.04 on `x86_64` only, and stops on each other system (lines 383 to 386).
- It masks ModemManager (lines 575 to 639). A computer that needs a cellular modem loses it.
- It installs chrony, which removes systemd-timesyncd, and records how to undo that (lines 1390 to 1398).
- It installs system packages and services. The PR1 brief says the same.

## Claims

"Allowed" means: the project can say it, with the limit in the same sentence. "Not verified" means: it can work,
and no result shows it. "Excluded" means: not part of this preview, and a preview result says nothing about it.

| Subject | Class | What can be said | Evidence |
| --- | --- | --- | --- |
| Clean installation on Linux Mint 22.3, x86-64 | Allowed, with its limit | It passed in a virtual computer with a simulated radio, also after a restart. Not on a real computer, not by a new operator | [02-proofs.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/02-proofs.md), [mARScom#124](https://github.com/Alex-Pennington/mARScom/pull/124) |
| Two stations exchanged a message after a restart | Allowed, with its limit | Into dummy loads, on the two development stations. It says nothing about range or about another station | [02-proofs.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/02-proofs.md) |
| Installation by a new operator without help | Not verified | This is what the preview tests | [07-evidence.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/07-evidence.md#before-use) |
| Ubuntu 24.04 | Not verified | The installer accepts it. No test result. The station monitor does not work on it | [PR1.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/PR1.md#install-pr1), install.sh lines 383 and 877 |
| Raspberry Pi | Excluded | A radio head only. The installer does not run on it | [03-support.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/03-support.md), install.sh line 386 |
| The two bench radios | Excluded from the preview | Known from the bench, into dummy loads. No radio is connected in the preview | [03-support.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/03-support.md) |
| 29 more radio models | Not verified | The setup marks those that it can transmit with "not tested on a real radio". It refuses the others as a transmitter | [03-support.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/03-support.md) |
| Live ALE, a link with a GhostNet station, a message on the air | Excluded | No transmitter is set up, and radio silence stays on. The bench result is into dummy loads between two stations of the project | [02-proofs.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/02-proofs.md), [04-limits.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/04-limits.md) |
| Practice traffic | Allowed, with its limit | It checks a message and does not send it. A practice result is not a delivery | [mARScom-web#56](https://github.com/Alex-Pennington/mARScom-web/issues/56), [04-limits.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/04-limits.md) |
| JS8Call, FLRig or another radio program on the same computer | Not verified | Nothing in the installer or the setup document names them. No test. The installer masks ModemManager and takes the time service; a second program that opens the same serial port or sound device was not tried | Search of install.sh, station_setup.py, guided_setup.py and operator-setup.md at the pinned commit: no match |
| USB stick, bootable image | Excluded | Separate work | [mARScom#59](https://github.com/Alex-Pennington/mARScom/issues/59), [05-guide.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/05-guide.md) |
| Installation without the internet | Excluded | The installation downloads packages and sources | [05-guide.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/05-guide.md), last line |
| Use after the installation with the network cable out | Not verified | To be measured in [mARScom#138](https://github.com/Alex-Pennington/mARScom/issues/138). A disconnected session does not show a disconnected installation | None yet |
| Time synchronization | Not verified | The installer puts chrony in place of systemd-timesyncd. With no local time server in the station values, chrony keeps its internet pools. How the station behaves with no time source was not tested | install.sh lines 1376 to 1398 |
| GhostNet address data in the address book | Not verified | An address can be entered by hand as a contact. The form of the public addresses passes the row check of the setup. No importer. A duplicate in the address book file is not tested on a station | [ADDRESSES.md](ADDRESSES.md) |

## The supplement

Small, and after the PR1 guide, never in its place:

1. [Installation and recovery](INSTALL.md): what to check, what changes, how to get the computer back.
2. [Address data](ADDRESSES.md): an address is not a channel. Synthetic examples only.
3. [Practice card](PRACTICE.md) and [extra report rows](REPORT-ROWS.txt): practice, the network cable out, restoration.

No frequency, no real call sign and no real station list goes into any of them. There is one report form, the one of PR1,
and one file with extra rows.

## Not part of this contract

The USB appliance ([mARScom#59](https://github.com/Alex-Pennington/mARScom/issues/59)) and the deferred service
bootstrap stay in their own work. This page has no invitation, no endorsement and no public release wording.

## What was checked for this page

The PR1 papers were read at `pr1` head `f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4`, and the installer at
`2886adfae386644e652febaeff495ee874e6d628`. Reading only. Nothing was installed, nothing was run on a station.
