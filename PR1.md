# PR1: pre-release 1

PR1 is a pre-release for alpha testers. It is not the final release. PR1 is this branch, `pr1`, and the branch has its own life cycle.

## State

| Item | State on 2026-12-30 |
|---|---|
| Phase | 0, scaffold. **PR1 is not ready for testers.** |
| Contents now | Candidate 9, tested index `d3aa32f`: the last version that passed T0, T1, the new setups and T6. Its limits are in [ROADMAP.md](ROADMAP.md) |
| Planned contents | Candidate 10. It does not exist yet |

This branch does not change by itself when `main` changes. In phase 0 it takes each candidate after its tests. `main` can hold a candidate that has not passed its tests.

## Which versions PR1 uses

`station-pins.txt` on this branch gives the exact commit of each repository. These commits together are PR1. Do not mix them with the newest commit of a repository.

## Life cycle

| Phase | Start | End |
|---|---|---|
| 0. Scaffold | This file | Candidate 10 passed its tests |
| 1. Cut | Candidate 10 is merged into this branch | The pins here are the pins that were tested |
| 2. Check | The tester documents agree with candidate 10 | Alex says that PR1 is ready |
| 3. Alpha test | Testers get PR1 | Alex ends the test |
| 4. Closed | A later version replaces PR1 | The branch stays, and does not change |

## Before the cut

- [x] Candidate 9 passed its tests and is merged into `main` (2026-12-30).
- [ ] The installer work is reviewed and is in candidate 10 (#111, parts 2 to 6, and mARScom-station #161).
- [ ] The guide cards are reviewed with candidate 9 (mARScom-apps #61). Then the tutorials are (mARScom-tutorials #6).
- [ ] Candidate 10 passed T0, T1, the new setups and T6 on the two stations.
- [ ] The installer can install PR1. Today `scripts/install.sh` of mARScom-station takes the version list from `main` of this repository, unless `MARSCOM_INDEX_REF` names another branch. PR1 needs its own default, or an instruction with the exact station commit and `MARSCOM_INDEX_REF`. The new setups of candidate 10 test that same way.
- [ ] The tester documents agree with candidate 10: brief, proofs, supported hardware and systems, known limits, test guide, report form. The drafts are in [docs/pr1](docs/pr1/README.md). They describe candidate 8.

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

A change comes through a pull request into `pr1`. During phase 0 the branch is prepared and can change at any time. Alex freezes it. After that, he decides when a change is merged.

## Public code

The repositories are public. Anyone can install any commit on their own computer. PR1 marks the commits that were tested together for the alpha test. It does not control who installs the code.
