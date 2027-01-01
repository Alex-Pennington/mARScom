# PR1 | Evidence and open decisions

**Draft · For reviewers only · Candidate 12 · 1 January 2027**

The evidence supports a bench result on two development stations. It does not prove that a new operator can install a
station without help.

## Versions

| Version record | Value |
| --- | --- |
| Tested index commit | [`495d6b6b2aac39693c8adc2c61086a4046cfc9fc`](https://github.com/Alex-Pennington/mARScom/commit/495d6b6b2aac39693c8adc2c61086a4046cfc9fc) |
| Installer (mARScom-station) | [`9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920`](https://github.com/Alex-Pennington/mARScom-station/commit/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920) |
| Assembled station commit | `8d4f53b2e71c0905ddc79b8bc600cf10faf07bfd` |
| Assembled core commit | `be53bfaea479f4bd9d3974d8317edfa063e72510` |

`station-pins.txt`, `station-files.txt` and `station-candidate.json` of the branch `pr1` are byte-identical to the tested
index commit. The assembled station and core are made on the computer. Their commits come from the receipt
`station-candidate.json`. They are not the commit of the installer.

## Where each result comes from

| Claim | Source | How to use it |
| --- | --- | --- |
| Two equal assemblies, core suite 83 of 83, clean installation and update in a virtual computer, T0 and T1 passed | [Index PR 166](https://github.com/Alex-Pennington/mARScom/pull/166) | Software results. The PR is older than T6 |
| New setups, T6 with 27 of 27 steps, first message with 11 keys; tone of Station Setup with candidate 11 | [Roadmap, step 2](https://github.com/Alex-Pennington/mARScom/blob/main/ROADMAP.md#step-2-complete-the-open-conditions) | Dummy loads only. The record does not say if a person looked at the TX light |
| A worker used only the printed text and the setup document, with `MARSCOM_INDEX_REF`: 21 questions, 102 keys, 21 minutes | [Index 111, acceptance run](https://github.com/Alex-Pennington/mARScom/issues/111) | An earlier join of candidate 10 and a virtual computer. It found nine faults, F1 to F9. The integration lead reports that candidate 10 has the corrections, and the later candidates have them too. The issue is still open. A program made the run, not a new operator |
| Requirements | [Install or edit a station](https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/docs/operator-setup.md) and [install.sh](https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh) | |
| Words on the screen in the guide | [station_setup.py](https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/station_setup.py) and [guided_setup.py](https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/guided_setup.py) | Read in the source, and compared again by a second reader for candidate 11. For candidate 12 the changes of these two files were read. No person has walked this guide on a computer yet |
| The steps of the guide, the practice mode, and a cut of the network, on a virtual computer | [Index 137](https://github.com/Alex-Pennington/mARScom/issues/137) and [Index 138](https://github.com/Alex-Pennington/mARScom/issues/138) | With candidate 10. A program made the steps. One case failed: a missing `export` line mixed two versions. Candidates 11 and 12 stop in that case |
| Update from candidate 10 to candidate 11, and the missing `git checkout` line | [Index 137](https://github.com/Alex-Pennington/mARScom/issues/137), comment of 31 December 2026 on candidate 11 | A virtual computer without a radio. A program typed the lines. |
| Update from candidate 11 and from candidate 10 to candidate 12, the two missing lines, and a clean installation with a restart and the checks, all with the final commits | [Index 137](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8272505860), comment of 1 January 2027 on candidate 12 | Virtual computers without a radio. A program typed the lines |
| Radio models and their mark "tested" | [Model files](https://github.com/Alex-Pennington/mARScom-station/tree/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/plans/radios) | |

The project reports the test results. The writer of these papers read the records and the sources and did not repeat a
test.

[Web 50](https://github.com/Alex-Pennington/mARScom-web/issues/50): seven browser tests need a station controller, and
no gate runs that set. The passes do not prove that each screen works.

## Decisions of Alex that these papers follow

- Slow computers are not simulated. Testers find on real computers what conforms (30 December 2026).
- The untested radio models are offered to alpha testers, with the mark (30 December 2026).
  The number then was 29 new models. With the older ones, 34 models are not tested. In the setup, four of
  the models that can transmit carry the mark. The others are listed as not supported to transmit, without it.
- The practice mode only checks a message and does not send it (30 December 2026).

## Before use

- [ ] A person who did not write the software walks the guide on a real computer, without help.
- [ ] The same on Ubuntu 24.04, or the brief names Linux Mint 22.3 only.
- [ ] The private way to return a report exists, and the invitation gives it with the two commits.
- [ ] Somebody answers the reports, and knows how to restore a test computer.
- [ ] Alex reads the papers and the screens, and says that PR1 is ready.
- [x] The guide cards (mARScom-apps #67) are merged and are in candidate 12.
- [ ] A person has read the 37 guide cards. The corrections of EMCON, RESENDS and MSG-OUTBOX are not part of the set that Alex approved.
- [ ] The corrected lessons (mARScom-tutorials #7) are merged.

Issue [111](https://github.com/Alex-Pennington/mARScom/issues/111) has a longer acceptance test. This short test does not
close it.
