# PR1 | Evidence and open decisions

**Draft · For reviewers only · Candidate 10 · 30 December 2026**

The evidence supports a bench result on two development stations. It does not prove that a new operator can install a
station without help.

## Versions

| Version record | Value |
| --- | --- |
| Tested index commit | [`0b5a6348b8a222d79f0293900a6a9faf6b9d523f`](https://github.com/Alex-Pennington/mARScom/commit/0b5a6348b8a222d79f0293900a6a9faf6b9d523f) |
| Installer (mARScom-station) | [`2886adfae386644e652febaeff495ee874e6d628`](https://github.com/Alex-Pennington/mARScom-station/commit/2886adfae386644e652febaeff495ee874e6d628) |
| Assembled station commit | `3237e02acf44f509df46413271a7a06bba63c88b` |
| Assembled core commit | `03354875767c677408620d293faeb7ca07d835ce` |

`station-pins.txt`, `station-files.txt` and `station-candidate.json` of the branch `pr1` are byte-identical to the tested
index commit. The assembled station and core are made on the computer. Their commits come from the receipt
`station-candidate.json`. They are not the commit of the installer.

## Where each result comes from

| Claim | Source | How to use it |
| --- | --- | --- |
| Two equal assemblies, core suite 83 of 83, clean installation in a virtual computer, T0 and T1 passed | [Index PR 124](https://github.com/Alex-Pennington/mARScom/pull/124) | Software results. The PR is older than T6 |
| New setups, T6 with 27 of 27 steps, first message with 11 keys, tone of Station Setup | [Roadmap, step 2](https://github.com/Alex-Pennington/mARScom/blob/main/ROADMAP.md#step-2-complete-the-open-conditions) | Dummy loads only. The TX light was not looked at |
| A worker used only the printed text and the setup document, with `MARSCOM_INDEX_REF`: 21 questions, 102 keys, 21 minutes | [Index 111, acceptance run](https://github.com/Alex-Pennington/mARScom/issues/111) | An earlier join of candidate 10 and a virtual computer. It found nine faults, F1 to F9. The integration lead reports that candidate 10 has the corrections. The issue is still open. A program made the run, not a new operator |
| Requirements | [Install or edit a station](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/docs/operator-setup.md) and [install.sh](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/scripts/install.sh) | |
| Words on the screen in the guide | [station_setup.py](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/scripts/station_setup.py) and [guided_setup.py](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/scripts/guided_setup.py) | Read in the source, and compared again by a second reader. Nobody has walked this guide on a computer yet |
| Radio models and their mark "tested" | [Model files](https://github.com/Alex-Pennington/mARScom-station/tree/2886adfae386644e652febaeff495ee874e6d628/plans/radios) | |

The project reports the test results. The writer of these papers read the records and the sources and did not repeat a
test.

[Web 50](https://github.com/Alex-Pennington/mARScom-web/issues/50): seven browser tests need a station controller, and
no gate runs that set. The passes do not prove that each screen works.

## Decisions of Alex that these papers follow

- Slow computers are not simulated. Testers find on real computers what conforms (30 December 2026).
- The 29 untested radio models are offered to alpha testers, with the mark (30 December 2026).
- The practice mode only checks a message and does not send it (30 December 2026).

## Before use

- [ ] A person who did not write the software walks the guide on a real computer, without help.
- [ ] The same on Ubuntu 24.04, or the brief names Linux Mint 22.3 only.
- [ ] The private way to return a report exists, and the invitation gives it with the two commits.
- [ ] Somebody answers the reports, and knows how to restore a test computer.
- [ ] Alex reads the papers and the screens, and says that PR1 is ready.
- [ ] The tutorials agree with the web changes of candidate 10.

Issue [111](https://github.com/Alex-Pennington/mARScom/issues/111) has a longer acceptance test. This short test does not
close it.
