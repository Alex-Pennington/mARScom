# GhostNet technical preview

**Candidate 12 · Internal review only · Clean installation · No radio**

No person has walked this C12 kit on a real computer. Wait for Alex’s decision. This project has no endorsement from GhostNet or S2 Underground. The pages explain an evaluation. They contain no software distribution, station data or USB image.

This preview requires a clean, spare x86-64 Linux Mint 22.3 computer and a browser window at least 1280 pixels wide. The PR1 pages also accept Ubuntu 24.04, which is outside this preview.

## Review order

Read [known limits](../../pr1/04-limits.md) first. Stop for a real station out of radio silence, any send question, a connected radio, a lock warning, a failed stage or a version mismatch. Do not retry a failed stage. Save observations safely, mark unattempted steps NOT RUN and use the prepared recovery plan.

| Order | Material | Expected result |
| --- | --- | --- |
| 1 | [Verify this folder](#check-this-folder) | Every listed file passes |
| 2 | [Contract](../CONTRACT.md#claims) and [computer requirements](../../pr1/03-support.md) | Spare Mint 22.3 computer, no radio, administrative changes understood |
| 3 | [Recovery plan](../INSTALL.md#how-to-get-the-computer-back) | A tested recovery method is available |
| 4 | [Report](../../pr1/06-report.txt) and [additional rows](../REPORT-ROWS.txt) | Copies outside the computer share a test ID |
| 5 | [PR1 guide](../../pr1/05-guide.md), steps 1–4, with [preflight](../INSTALL.md#check-before-the-installer-starts) between steps 2 and 3 | Connected clean installation. Local browser, ARS and No transmitter |
| 6 | [V1](../INSTALL.md#check-after-the-setup) | Exact versions and verification before restart |
| 7 | Guide steps 5–6 and [edit notes](../INSTALL.md#restart-and-edit) | Four checks after each restart and immediately after the change |
| 8 | [Practice and disconnected checks](../PRACTICE.md) | Record P1–P10 and D1–D4 separately |
| 9 | [Reporting](../REPORT.md) and [recovery](../INSTALL.md#how-to-get-the-computer-back) | Preserve sanitized results off the machine and complete R1 |

## The version

When the PR1 guide asks you to compare commits with an invitation, use this table instead. This kit contains no invitation and gives no permission to start a test.

| Name in the guide | Commit |
| --- | --- |
| INSTALLER | `9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920` |
| INDEX | `495d6b6b2aac39693c8adc2c61086a4046cfc9fc` |

Use these together with the [PR1 installation instructions](../../../PR1.md#install-pr1). Keep the release folder in place. Only a first installation is in scope. A computer with an existing installation is ineligible.

## Evidence and limits

[Bench results](../../pr1/02-proofs.md) and the [evidence register](../../pr1/07-evidence.md) describe the tested builds. A program completed a [clean install with the final C12 commits](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8272505860) on a virtual computer without a radio. That run covered the first restart and step 5. Only the earlier automated rehearsal covered the edit and disconnected practice. Neither run establishes that a person can finish this kit unaided. [Address data](../ADDRESSES.md) is reading only. Never load an upstream roster.

After the edit, read the result in the open setup window before pressing Enter. C12 queues all messages in one request or none. Stop if practice changes the live queue. The 37 guide cards still await human review.

Alex still decides the licence of the papers, the private route for reports and who answers them. No contact or distribution is authorized.

## Check this folder

In a terminal in the extracted folder, run the following command.

```sh
sha256sum -c SHA256SUMS
```

Every line must end with OK. Compare the kit ID and sources with [MANIFEST.txt](MANIFEST.txt). These documents open locally. Links marked **(internet)** leave the kit. Installation requires internet access.

[Sources and licences](SOURCES.md) · [Changes](CHANGES.md) · [Rebuild](REBUILD.md)
