# The pinned installation and how to get the computer back

**Draft for review · 31 December 2026 · Internal · Not for evaluators yet · [mARScom#133](https://github.com/Alex-Pennington/mARScom/issues/133)**

The installation text of PR1 is in [PR1.md, "Install PR1"](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/PR1.md#install-pr1)
and in steps 2 and 3 of the [PR1 guide](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/docs/pr1/05-guide.md).
This page copies none of it. It says why the two commits must be given, what to check before and after, what the
installer changes, and how the evaluator gets the computer back.

Read in [install.sh](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/scripts/install.sh),
[install_fresh.sh](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/scripts/install_fresh.sh)
and [operator-setup.md](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/docs/operator-setup.md)
at the installer commit of PR1. **Nobody ran the installer for this page.** The project ran
installations of candidate 10 in a virtual computer, by a program and not by a person: one of an earlier build from the
printed text, and one of the tested version with a simulated radio
([mARScom#131](https://github.com/Alex-Pennington/mARScom/issues/131#issuecomment-8249847389)). That record names no
run with **No transmitter** and the tested version. A walk by a person on a real computer is open.

## Why two commits

- The folder `mARScom-station` that the evaluator clones is the installer. The checkout command in the guide sets its commit.
- The installer then fetches the index. On a first run without `MARSCOM_INDEX_REF` it takes `main`
  (install.sh lines 52 and 696 to 697). `main` can hold a candidate that did not pass its tests. With the variable,
  it takes the pins of that index commit.
- So a first installation without the `export` line is **not PR1**, also when everything passes.
- The same fault occurs when somebody changes an installed station to another version and forgets the line. The
  installer of candidate 10 then joins two versions and reports success
  ([mARScom-station#170](https://github.com/Alex-Pennington/mARScom-station/issues/170)). So the preview has **no update
  steps**. For another version, restore the computer and install again.

## Check before the installer starts

The PR1 guide has both lines already: `git rev-parse HEAD` and `printenv MARSCOM_INDEX_REF`. Both must be the two
commits of [the version table in PR1.md](https://github.com/Alex-Pennington/mARScom/blob/f88196a4cbf2d46ccc940b7e2fc1977c7a40dba4/PR1.md#install-pr1). One more check, which changes nothing, can go before the real run:

```sh
scripts/install.sh --guided --dry-run --screen none
```

The setup document names this form "to check only". If it reports a problem, stop and write it down.

## Check after the setup

Do this after step 4 of the PR1 guide, **before the first restart**, so that a wrong version does not cost the whole
test. The last line belongs to step 5 of the guide, after the restart. The result goes into row V1 of
[REPORT-ROWS.txt](REPORT-ROWS.txt).

| Check | Command | Must show |
| --- | --- | --- |
| The installer folder did not move | `git -C ~/mARScom-station rev-parse HEAD` (use the place where you cloned it) | The INSTALLER commit |
| The index that was installed | `git -C ~/.local/share/marscom-install/src/mARScom rev-parse HEAD` | The INDEX commit |
| The installed files against the record | `scripts/install.sh --verify` in the installer folder | "Verify: the installed files and units match the record." It changes nothing on the station |
| The station | The three commands of step 5 of the PR1 guide | Values agree, radio silence on |

If one commit is different or a file is missing: **stop**, mark the step FAIL and the later rows NOT RUN, and keep
the short text of the message without private data. Do not install again over it.

The table comes from reading (install.sh lines 65, 67 and 675 to 697 for the index, 1559 to 1570 for `--verify`). A walk
must confirm it before an evaluator gets it. The record that `--verify` compares with is made by the same installation.
It does not show the version, so the two commit lines are necessary too.

## What the computer needs and what changes

| Subject | Fact | Source |
| --- | --- | --- |
| System | Linux Mint 22.3 or Ubuntu 24.04, `x86_64`. Each other system is refused before a change | install.sh lines 383 to 386 |
| Disk | At least 3 GiB free in the home filesystem before the installation. The space in the end is not measured | operator-setup.md; PR1 `03-support.md` |
| Desktop | Local browser keeps the desktop. The station monitor is Mint only, replaces the desktop at start, and is not part of the preview | operator-setup.md |
| Downloads | System packages, and the sources of each pinned repository. A Git download that sends almost nothing for 60 seconds ends with a message; the package tools have their own limits | install.sh lines 60 to 61 |
| ModemManager | Masked and stopped. It stays masked also after `--undo-quiet` | install.sh lines 575 to 639 |
| Time service | chrony is installed, which removes systemd-timesyncd. The installer writes how to undo it into `~/.local/state/marscom-install/undo-time` | install.sh lines 1390 to 1398 |
| Where it puts things | Programs and sources under `~/.local/share/marscom-install`, its records under `~/.local/state/marscom-install`, commands in `~/.local/bin`, station tables in `/etc/greybeard-ale`, records in `/srv/greybeard-store`, and system services | install.sh lines 65 to 83 and 1186 to 1187 |
| The installer folder | Must stay in place. The setup editor and the check at each start run from it | operator-setup.md, first lines |
| Password | `sudo` asks for it. The installer does not run as root | install.sh, head |

## A connected installation and local use afterward

The installation needs the internet, or mirrors that come with a release. Nothing here shows an installation
without them. After the setup, the station screen is on `127.0.0.1` on the same computer. If the screen, the help,
a change and the practice check work with the network cable out is **not measured**: steps
D1 to D4 of the [practice card](PRACTICE.md) ask for it, and [mARScom#138](https://github.com/Alex-Pennington/mARScom/issues/138) measures it. One known tie to the network stays: with no
local time server in the station values, chrony keeps its internet time sources.

## How to get the computer back

**The supported way for the preview is a disposable computer.** Before the installation, make one of these, and
try that it works:

1. A virtual computer with a snapshot taken before step 2 of the guide. To go back, return to the snapshot.
2. A spare computer with a full disk image or a fresh system installation that the evaluator can repeat.

The installer has no command that removes the whole station and puts every package and service back. What it has:

- `scripts/install.sh --undo-quiet` puts back what stage 1 turned off. ModemManager stays masked.
- The record `undo-time` gives the commands for the time service.
- `scripts/install.sh --fresh` builds the station again. It is not a removal, it keeps records and tables, and it
  is not part of the preview.

So do not tell an evaluator that the installation can be undone by a command. Do not use a daily computer or a
working station. This is the same rule as in the PR1 brief.

## Stop rules

Those of the PR1 guide, step 3, item 5, and of `04-limits.md`: at a failed stage, a failed check or a warning that
transmit is not locked, stop. Mark the installation FAIL and the later rows NOT RUN. Keep a short text without
private data. No retry in the test, no skipped test, no reset that deletes, and no general `sudo` workaround.

## Gaps

- The sequence and the checks after the setup need one walk on a disposable Mint 22.3 computer
  ([mARScom#137](https://github.com/Alex-Pennington/mARScom/issues/137)).
- The space on the disk at the end, and the size of the downloads, are not measured here.
  `docs/installation-needs.md` in the index has measurements for earlier candidates; they are not candidate 10.
