# mARScom

**This is the branch `pr1`, for pre-release 1. It is not ready for testers. Read [PR1.md](PR1.md) first.**

mARScom makes one Linux computer into a complete MARS radio station. It has the modems, automatic link establishment (ALE), message handling and an operator screen that you control with the keyboard. It is built to the published standards for HF data and messages: MIL-STD-188-110, MIL-STD-188-141, STANAG 5066 and the ACP message procedures. The [roadmap](ROADMAP.md) names the known differences.

This repository is the index of the project. It holds the roadmap and the list of versions that belong together. The programs are in the [child repositories](#child-repositories).

## State now

- **There is no release for general use yet.** The project is in tests on two development stations, into dummy loads.
- The [roadmap](ROADMAP.md) is the current plan. Its step 2 starts with the newest tested version, the test results and the known limits.
- Pre-release 1, for invited testers, is in preparation on the [branch `pr1`](https://github.com/Alex-Pennington/mARScom/blob/pr1/PR1.md).
- Open work is in the [issues](https://github.com/Alex-Pennington/mARScom/issues).

## Install

You need an x86-64 computer with Linux Mint 22.3 or Ubuntu 24.04, 3 GiB of free space in the home folder and an internet connection. You do not need a radio to try it.

Read [Install or edit a station](https://github.com/Alex-Pennington/mARScom-station/blob/main/docs/operator-setup.md) first. Install Git. Then get the installer and start it as your normal user, without sudo:

```sh
git clone --branch RELEASE https://github.com/Alex-Pennington/mARScom-station.git
cd mARScom-station
export MARSCOM_INDEX_REF=INDEX
scripts/install.sh --guided
```

A release has two versions that belong together. `RELEASE` is the version of the installer. `INDEX` is the commit of this repository, and it selects the versions of all other programs. Use the two values that you received with your invitation. Without `INDEX`, the installer takes the newest state of this repository, which can be a version that is still in test.

Keep the folder `mARScom-station` in place after the installation, because the station uses it. The installer changes the services of the computer, so use a computer that you can set up again.

Keep the radio off, or connected to a dummy load, until the station checks are complete. You are responsible for your licence, your frequencies and each transmission.

## Child repositories

| Repository | What it holds |
|---|---|
| [mARScom-station](https://github.com/Alex-Pennington/mARScom-station) | Installer, setup, radio control, scanning, keying and its safety locks |
| [mARScom-web](https://github.com/Alex-Pennington/mARScom-web) | Operator screen |
| [mARScom-apps](https://github.com/Alex-Pennington/mARScom-apps) | Message forms, file transfer, bulletin board, voice, storage and the message core |
| [mARScom-network](https://github.com/Alex-Pennington/mARScom-network) | Routing, queues, retries and delivery |
| [mARScom-link](https://github.com/Alex-Pennington/mARScom-link) | ALE, link quality and STANAG 5066 |
| [mARScom-modem](https://github.com/Alex-Pennington/mARScom-modem) | Signal processing and modem waveforms |
| [mARScom-contracts](https://github.com/Alex-Pennington/mARScom-contracts) | Interface definitions between the repositories, with test data |
| [mARScom-harness](https://github.com/Alex-Pennington/mARScom-harness) | Live test of two stations (T6) |
| [mARScom-audit](https://github.com/Alex-Pennington/mARScom-audit) | Measurements, test runners and stored evidence |
| [mARScom-tutorials](https://github.com/Alex-Pennington/mARScom-tutorials) | Lessons for the operator |
| [mARScom-ask](https://github.com/Alex-Pennington/mARScom-ask) | Ask, an optional AI help window. The user installs it with his own Claude Code or Codex. It is not part of the installer |
| [mARScom-agents](https://github.com/Alex-Pennington/mARScom-agents) | Instructions for the AI agents that work on these repositories. No product code |

The [repository plan](REPOSITORIES.md) tells how the first eight repositories divide the work.

## For developers

- [STATIONS.md](STATIONS.md): build the release from its parts and run the tests.
- [station-pins.txt](station-pins.txt): the commit of each repository that is part of the release. [station-files.txt](station-files.txt): the owner and place of each file. [station-candidate.json](station-candidate.json): the receipt of the build.
- The scripts and `station-*` files at the root build and check a release. The installer and the tests read some of them by name, so they stay at the root.
- [Installation needs](docs/installation-needs.md), [service modules](docs/service-modules.md) and [the ten operator steps](docs/ten-steps.md): design documents.

## Evidence and history

- Results of the newest version: [roadmap, step 2](ROADMAP.md#step-2-complete-the-open-conditions).
- Measurements and raw records: [mARScom-audit](https://github.com/Alex-Pennington/mARScom-audit).
- Phase reports 1 to 51, the first inventory, old scripts and the earlier release notes: [history](history/README.md).

**Did a link to a file such as `PHASE51.md` or `verify-phase9.sh` fail?** The file moved to [history/phases](history/phases) and kept its name.
