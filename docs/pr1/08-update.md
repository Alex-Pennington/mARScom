# Update from candidate 10 to candidate 11

**PR1 · Draft · Candidate 11 · 31 December 2026**

This page is for a computer that has candidate 10 already. **It is not a part of the test of a new operator.** That test
starts on a clean computer, with the [guide](05-guide.md). The page was tested on a station **without a radio**. Do not use it
on a station with a radio.

The two commits of candidate 11 belong together:

- Installer, mARScom-station: `f25da190e5c0b15fe6b62d602e18bcde226bed3a`
- Index, mARScom: `e146bd37f28bb08ca4d5fd28c594c38c9fde130a`

## 1. Get the new version

Open one terminal. Type every line, in this order, in this one window. Do not start the installer yet.

```sh
cd mARScom-station
git fetch
git checkout f25da190e5c0b15fe6b62d602e18bcde226bed3a
export MARSCOM_INDEX_REF=e146bd37f28bb08ca4d5fd28c594c38c9fde130a
git rev-parse HEAD; printenv MARSCOM_INDEX_REF
```

- `git fetch` can print download lines or nothing. Neither is an error.
- `HEAD is now at f25da19` means that the checkout worked. A text about a "detached HEAD" is not an error.

## 2. Compare the two numbers

**Do this before you start the installer.** The last command prints two numbers, one below the other:

1. The first must be `f25da190e5c0b15fe6b62d602e18bcde226bed3a`.
2. The second must be `e146bd37f28bb08ca4d5fd28c594c38c9fde130a`.

If one is different or missing, **do not run the installer.** Close the terminal, open a new one, and type all the lines of step 1 again.

> **Warning.** Without the `git checkout` line, the old installer of candidate 10 runs. It mixes the two versions, it
> reports success, and the checks of the station pass too. Only these two numbers show the fault.

## 3. Install

```sh
scripts/install.sh --guided
```

| Screen | Answer |
| --- | --- |
| Select the display | Local browser |
| Select the equipment to check | No transmitter |
| Password | Your password. The computer can ask for it again |
| Install the station programs and the startup check on this computer? | `Y` |
| YOUR VALUES | Look at the values, then press Enter |
| INSTALL NOW? | Install |
| Apply the listed changes, including any removals? | Read the list. Each line must say **Keep** or **Active**. Then type `Y`. If the list has a removal or a changed value, do not type `Y`. Write it down and stop |

The update takes about 20 minutes, or longer on a slow computer. During the long stage the screen shows
**The installer still works**. At the end it shows **The installation is complete** and **Station services are running.
Checked values agree. Radio silence (EMCON) is on.**

## 4. Restart and check

Restart the computer. Radio silence is then on. **Leave it on.** A message that waited in the OUTBOX is still there.

Run these lines. They must show the two commits of candidate 11, the installer first:

```sh
git -C ~/mARScom-station rev-parse HEAD
git -C ~/.local/share/marscom-install/src/mARScom rev-parse HEAD
```

Then do the checks of [step 5 of the guide](05-guide.md#5-restart-and-check), with your own values.

## If something is different

| What you see | What it means and what to do |
| --- | --- |
| **REFUSED: This folder and the version list are not of the same version** | Nothing was changed on the station. The `export` line is missing or wrong. **Do not type the lines or the index number of the screen.** Open a new terminal and start again at step 1 of this page |
| The update ran without the `git checkout` line | The versions are mixed, also when all checks pass. Do steps 1 to 4 again, with all lines. In the test this repaired the station, and nothing was lost |
| The check says **The versions do not agree** | The folder has the new version and the station has the old one. Complete the update |
| A stage fails | Write down the stage, the name of the failed check and the time. Stop there |

## What is proved

| Checked on a virtual computer with Linux Mint 22.3, without a radio | Result |
| --- | --- |
| Update with all lines | Passed, 17 minutes. The station call, two contacts, the node addresses and one waiting message stayed |
| Update without the `export` line | The installer stopped before any change |
| Update without the `git checkout` line | The versions were mixed and the installer reported success. The two numbers showed it |
| The same station, then all lines | Repaired. Nothing was lost |

A program typed the lines. Not tested: a person, a real computer, Ubuntu 24.04, a station with a radio, and a message sent
or received after the update. Source: the comment of 31 December 2026 in
[mARScom 137](https://github.com/Alex-Pennington/mARScom/issues/137).
