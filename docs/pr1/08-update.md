# Update from candidate 10 or 11 to candidate 12

**PR1 · Draft · Candidate 12 · 1 January 2027**

This page is for a computer that has candidate 10 or 11 already. **It is not a part of the test of a new operator.** That test
starts on a clean computer, with the [guide](05-guide.md). The page was tested on a station **without a radio**. Do not use it
on a station with a radio.

The two commits of candidate 12 belong together:

- Installer, mARScom-station: `9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920`
- Index, mARScom: `495d6b6b2aac39693c8adc2c61086a4046cfc9fc`

## 1. Get the new version

Open one terminal. Type every line, in this order, in this one window. Do not start the installer yet.

```sh
cd mARScom-station
git fetch
git checkout 9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920
export MARSCOM_INDEX_REF=495d6b6b2aac39693c8adc2c61086a4046cfc9fc
git rev-parse HEAD; printenv MARSCOM_INDEX_REF
```

- `git fetch` can print download lines or nothing. Neither is an error.
- `HEAD is now at 9dcfd5e` means that the checkout worked. A text about a "detached HEAD" is not an error.

## 2. Compare the two numbers

**Do this before you start the installer.** The last command prints two numbers, one below the other:

1. The first must be `9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920`.
2. The second must be `495d6b6b2aac39693c8adc2c61086a4046cfc9fc`.

If one is different or missing, **do not run the installer.** Close the terminal, open a new one, and type all the lines of step 1 again.

> **Warning, for a computer with candidate 10.** Without the `git checkout` line, the old installer of candidate 10 runs. It
> mixes the two versions, it reports success, and the checks of the station pass too. Only these two numbers show the
> fault. The installer of candidate 11 stops in this case, before any change.

## 3. Install

```sh
scripts/install.sh --guided
```

**After the stages, before the list YOUR VALUES, the installer tells you to press F11 and then `y`. Do not do that.** It turns
radio silence off.

| Screen | Answer |
| --- | --- |
| Select the display | Local browser |
| Select the equipment to check | No transmitter |
| Password | Your password. The computer can ask for it again |
| Install the station programs and the startup check on this computer? | `Y` |
| YOUR VALUES | Look at the values, then press Enter |
| Install them again? | `N`. The values are the same as before, and the new programs are installed already |
| Only if you see it: INSTALL NOW?, and then a list with the question "Apply the listed changes, including any removals?" | The setup found a difference. Select **Install** and read the list. Each line must say **Keep** or **Active**, or name **No transmitter**. Then type `Y`. If the list has a removal or a changed value, do not type `Y`. Write it down and stop |

The update takes about 20 minutes, or longer on a slow computer. During the long stage the screen shows
**The installer still works**. After the `N` the setup ends without a text that says "complete". That is correct: step 4 shows
the result.

## 4. Restart and check

Restart the computer. Radio silence is then on. **Leave it on.** A message that waited in the OUTBOX is still there.

If the browser was open during the update, close the old tab and open the station page again. An old tab can keep the old
screen.

Run these lines. They must show the two commits of candidate 12, the installer first:

```sh
git -C ~/mARScom-station rev-parse HEAD
git -C ~/.local/share/marscom-install/src/mARScom rev-parse HEAD
```

Then do the checks of [step 5 of the guide](05-guide.md#5-restart-and-check), with your own values.

## If something is different

| What you see | What it means and what to do |
| --- | --- |
| **REFUSED: This folder and the version list are not of the same version** | Nothing was changed on the station. The `export` line or the `git checkout` line is missing or wrong. **Do not type the lines or the index number of the screen.** Open a new terminal and start again at step 1 of this page |
| Only from candidate 10: the update ran without the `git checkout` line | The versions are mixed, also when all checks pass. Do steps 1 to 4 again, with all lines. In the test this repaired the station, and nothing was lost |
| The check says **The versions do not agree** | The folder has the new version and the station has the old one. Complete the update |
| A stage fails | Write down the stage, the name of the failed check and the time. Stop there |

## What is proved

| Checked on virtual computers with Linux Mint 22.3, without a radio | From candidate 11 | From candidate 10 |
| --- | --- | --- |
| Update with all lines | Passed, 18 minutes | Passed, 18 minutes |
| Update without the `export` line | The installer stopped before any change | Tested in the update to candidate 11 only: the installer stopped before any change |
| Update without the `git checkout` line | The installer stopped before any change | The versions were mixed, and all checks reported success. The two numbers show it |
| The same station, then all lines | Passed | Repaired |

The station call, the contacts, the node addresses and one waiting message stayed after each update and each repair. Radio silence was on after
each restart. A program typed the lines. Not tested: a person, a desktop
terminal, an interrupted update, a real computer, Ubuntu 24.04, a station with a radio, and a
message sent or received after the update. Source: the [comment of 1 January 2027](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8272505860) in mARScom 137, with the final commits.
