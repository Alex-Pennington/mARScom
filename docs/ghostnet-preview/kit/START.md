# GhostNet technical preview | Start here

**Internal review draft · Not for evaluators · Distribution on hold · Candidate 10**

**Nobody has walked this kit, and nobody has walked the PR1 guide in it.** The practice card, the checks after the setup and the steps with the network cable out
come from reading the sources. A walk on a virtual computer is planned
([mARScom#137](https://github.com/Alex-Pennington/mARScom/issues/137),
[mARScom#138](https://github.com/Alex-Pennington/mARScom/issues/138)). Until its result is in, this kit stays a draft.

This is not an invitation and does not authorize operation. The project is independent. GhostNet has not reviewed or
approved this kit. Alex decides if and to whom it goes.

## What it is

One question: can a person set up an amateur (ARS) station on a **spare computer with no radio**, restart it, change it,
check a practice message and give a useful report? The kit has papers only. It has no program, no station file, no
credential and no USB image.

**Stop at once** if radio silence is off for the station, a question to send opens, a radio is found, or the setup warns
that transmit is not locked. Read [known limits](../../pr1/04-limits.md) before you start.

## Do it in this order

| Step | Paper | Walked? |
| --- | --- | --- |
| 1. Check that this folder is complete | [Below](#check-this-folder) | Yes, by the tool |
| 2. Know what is claimed and what is not | [Contract and support matrix](../CONTRACT.md#claims) | Does not apply |
| 3. Check your computer | [Computers, systems and devices](../../pr1/03-support.md) | No |
| 4. Make the snapshot or the disk image, and try it | [Get the computer back](../INSTALL.md#how-to-get-the-computer-back) | No |
| 5. Open the report on another device or print it | [PR1 form](../../pr1/06-report.txt) and [extra rows](../REPORT-ROWS.txt) | No |
| 6. Fetch the installer, check only, install, enter the values | [PR1 guide](../../pr1/05-guide.md), steps 1 to 4, with the two commits below. Before step 3 of the guide: [check only](../INSTALL.md#check-before-the-installer-starts) | No |
| 7. Check the installed version, **before the first restart** | [Check after the setup](../INSTALL.md#check-after-the-setup) | No |
| 8. Restart, change, restart | [PR1 guide](../../pr1/05-guide.md), steps 5 and 6 | No |
| 9. Practice, then with the network cable out | [Practice card](../PRACTICE.md) | No |
| 10. Look that the report is on another device or on paper | The restoration erases the test computer | No |
| 11. Restore the computer, then complete row R1 | [Get the computer back](../INSTALL.md#how-to-get-the-computer-back) | No |

After a stop, go to step 10.

About GhostNet address data: [an address is not a channel](../ADDRESSES.md). No step needs it.

## The version

Both commits belong together. A result with another commit is not a result of this kit.

| Name in the guide | Commit |
| --- | --- |
| INSTALLER | `2886adfae386644e652febaeff495ee874e6d628` |
| INDEX | `0b5a6348b8a222d79f0293900a6a9faf6b9d523f` |

In the guide, put these two commits in place of INSTALLER and INDEX. There is one way to install: the
[PR1 text](../../../PR1.md#install-pr1). **There are no update steps.** Candidate 10 can join two versions and report
success ([mARScom-station#170](https://github.com/Alex-Pennington/mARScom-station/issues/170)). To use another version,
restore the computer first.

## What is known and not known

- [Support matrix](../CONTRACT.md#claims): allowed, not verified and excluded claims, each with its evidence.
- [Known limits](../../pr1/04-limits.md) and [results of the station test](../../pr1/02-proofs.md).
- Not shown by any result: a new operator without help, a real computer, Ubuntu 24.04, use with the cable out, and a
  duplicate name or address in the address book file on a station.
- The download size, the disk space in the end and the time on a real computer are not measured. Our run on a virtual
  computer took 21 minutes with an earlier build of candidate 10.
- There is no confirmed private way to return a report yet. An evaluator cannot start before it exists.

## Check this folder

All papers open without the internet. A link with the mark **(internet)** needs it, and no step depends on such a link.
The installation itself needs the internet. In a terminal in this folder:

```sh
sha256sum -c SHA256SUMS
```

Each line must end with `OK`. The list of files with their sizes, sources and checksums is in
[MANIFEST.txt](MANIFEST.txt).

For reviewers: [sources, downloads and licences](SOURCES.md) · [changes](CHANGES.md) · [build this kit again](REBUILD.md)
