# PR1: pre-release 1

PR1 is a pre-release for alpha testers. It is not the final release. PR1 is this branch, `pr1`, and the branch has its own life cycle.

## State

| Item | State on 2027-01-01 |
|---|---|
| Phase | 2, check. **PR1 is not ready for testers.** |
| Contents now | Candidate 12, tested index `495d6b6`, station assembly `8d4f53b`. It passed T0, T1, the new setups of both stations, T6 and the first message after a restart. Its limits are in [ROADMAP.md](ROADMAP.md), step 2 |
| Before testers get it | A person walks the guide on a real computer, and Alex says that PR1 is ready |

This branch does not change by itself when `main` changes. Until Alex freezes it, it can take a later candidate after its tests. `main` can hold a candidate that has not passed its tests.

## Which versions PR1 uses

`station-pins.txt` on this branch gives the exact commit of each repository. These commits together are PR1. Do not mix them with the newest commit of a repository.

## Install PR1

This text is for the review. Do not give it to testers before Alex says that PR1 is ready.

PR1 has two exact commits. They belong together:

- Installer, mARScom-station: `9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920`
- Index, this repository: `495d6b6b2aac39693c8adc2c61086a4046cfc9fc`

Use a spare x86-64 computer with Linux Mint 22.3 or Ubuntu 24.04. Open a terminal with Ctrl+Alt+T. Run `git --version`. If the computer says that Git is missing, install it. Only this step
uses `sudo`, and the computer can ask for your password:

```sh
sudo apt update
sudo apt install git
git --version
```

When `git --version` prints a version, run these lines as your normal user, without `sudo`:

```sh
git clone https://github.com/Alex-Pennington/mARScom-station.git
cd mARScom-station
git checkout 9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920
export MARSCOM_INDEX_REF=495d6b6b2aac39693c8adc2c61086a4046cfc9fc
git rev-parse HEAD
printenv MARSCOM_INDEX_REF
```

The last two lines show the two commits. Compare them with the list above. If one is different or missing, stop. If both
are correct, start the installer:

```sh
scripts/install.sh --guided
```

- The line with `MARSCOM_INDEX_REF` is necessary at the first installation. Without it, the installer takes the newest state of `main`, which is not PR1. The installer of candidate 12 stops when the two versions do not agree.
- If the installation stops and you open a new terminal, go to the same folder and give the `export` line again.
- Keep the folder `mARScom-station` in place. The station uses it.
- When the screen shows "Select the display", the installer runs. Continue with step 3 of the [guide](docs/pr1/05-guide.md), item 1, and do not start the installer again.
- The questions of the setup are in [Install or edit a station](https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/docs/operator-setup.md).

Not tested in candidate 12: Ubuntu 24.04, an installation with a station monitor, a complete Station Setup on a computer with a real radio, and 34 of the radio models.

This text is for a first installation. **For a computer that has candidate 10 or 11, use the [update page](docs/pr1/08-update.md).** Do not use the lines above for an update.

## Life cycle

| Phase | Start | End |
|---|---|---|
| 0. Scaffold | This file | A candidate passed its tests |
| 1. Cut | The candidate is merged into this branch | The pins here are the pins that were tested |
| 2. Check | The tester documents agree with the candidate in this branch | Alex says that PR1 is ready |
| 3. Alpha test | Testers get PR1 | Alex ends the test |
| 4. Closed | A later version replaces PR1 | The branch stays, and does not change |

## Before the cut

- [x] Candidate 9 passed its tests and is merged into `main` (2026-12-30).
- [x] The installer work is reviewed and is in candidate 10 (#111, parts 2 to 6, and mARScom-station #161).
- [x] The guide cards are in candidate 10 (mARScom-apps #61).
- [x] The tutorials are merged (mARScom-tutorials #6). Their pins and the cards START, GW-STEPS and TRAINING are those of candidate 10. Candidate 11 has the corrected cards EMCON and MSG-SENDING. Candidate 12 has the 37 cards of mARScom-apps #67, and later corrections of EMCON, RESENDS and MSG-OUTBOX. No person has read them.
- [x] The lessons are compared with candidate 10 (mARScom-tutorials #7, a draft, not merged).
- [x] Candidate 10 passed T0, T1, the new setups and T6 on the two stations (2026-12-30).
- [x] Candidate 11 passed the same tests (2026-12-31).
- [x] Candidate 12 passed the same tests (2027-01-01), and this branch has it.
- [x] The instruction with the two exact commits is written. See [Install PR1](#install-pr1).
- [ ] A person who did not write the software installs PR1 with these instructions on a real computer.
- [x] The tester documents are written for candidate 12, as drafts: [docs/pr1](docs/pr1/README.md).
- [ ] Alex has read the tester documents.

## Which computers conform

Testers find this on their own computers. A virtual machine with a limited processor does not decide it (Alex, 2026-12-30).

- No minimum speed is set before the alpha test.
- A stop in the installer is a useful result. The tester marks the installation FAIL and the later steps NOT RUN, stops there, and sends the report. An offer to open the setup or the browser after a stop is not permission to go on. The report gives the computer model, the processor, the memory, the disk type, the stage, the name of the failed check and the time that it took.
- The list of computers that conform comes from these reports. Each line names the PR1 commit.

## Corrections after the cut

1. A tester reports a fault as an issue. The issue gives the PR1 commit.
2. The correction goes into `main` of the repository that has the fault.
3. If PR1 needs the correction, that repository gets its own `pr1` branch. It starts from the commit that is pinned here. Only the correction goes into it.
4. The pin on this branch then moves to the corrected commit. It needs a new receipt (`station-candidate.json`), and sometimes a new line in `station-files.txt`. The assembly refuses a changed pin without them.
5. The new set of pins is tested before testers get it: two equal assemblies, T0, T1, the new setups of both stations, and T6. A change to the modem core needs the 99-hour test first.

New functions go into `main` only.

## Changes to this branch

A change comes through a pull request into `pr1`. Until Alex freezes the branch, it is prepared and can change at any time. After that, he decides when a change is merged.

## Public code

The repositories are public. Anyone can install any commit on their own computer. PR1 marks the commits that were tested together for the alpha test. It does not control who installs the code.
