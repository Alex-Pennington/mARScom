# Which computer can I use?

**PR1 · Draft support list · C8 reference · 30 December 2026**

The proposed exercise uses **one spare PC and no radio**. Use the desktop
browser. A computer that passes the installer checks can still fail a later
step. The project has not proved an unaided installation on a new tester's PC.

## Check before you install

| Item | Requirement for this exercise |
| --- | --- |
| Computer | A dedicated Intel or AMD PC. `uname -m` must show `x86_64`. Use a keyboard and display. |
| System | Linux Mint **22.3** or Ubuntu **24.04**, with systemd running. Use an installed desktop and a local browser. |
| Tools | Use a terminal with Git and Python 3. The reviewer must supply a Station checkout with its Git revision intact. |
| Account | A regular user who can run `sudo`. Run the installer as that user. In the home folder path, use only letters A to Z or a to z, digits, dots, slashes, underscores and hyphens. |
| Storage | At least **3 GiB free on the home filesystem** to pass the first check. Allow space for downloads, builds and data. The final space requirement has not been established. |
| Network | Working internet access to system package servers, GitHub and the npm registry. Use a computer that does not depend on a cellular modem. Setup disables ModemManager. |
| Materials | A restorable backup, the approved Station folder, the matching index revision, the guide and a private way to return the form. |
| Connections | Disconnect radios, keying and control interfaces, radio sound devices and remote radio heads. No receiver or antenna is needed. |

The [public devices page](https://marscom.app/devices) discusses a wider set of
equipment. Its older Linux versions and Debian examples do not pass the
[C8 desktop installer checks](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/scripts/install.sh#L349-L363).
A newer version number alone is insufficient. The dedicated full-screen
station display needs the Mint Chromium package. Ubuntu's standard Chromium
package does not meet that check.

## Equipment evidence outside this exercise

These examples describe project experience. They are **not minimum
specifications** or permission to connect equipment.

| Equipment | What the evidence supports |
| --- | --- |
| Dell OptiPlex 5070, Mint 22.3, Yaesu FT-897D and SCU-17 | The project lists a development station with local USB control, audio and push-to-talk (PTT). The FT-897D file records a dummy-load test. |
| HP EliteDesk 800 G5 Mini, Mint 22.3, Yaesu FT-857D | The reported setup uses a Pi 4 and DRAWS radio head. The C8 FT-857D driver file does not mark a direct connection as tested. |
| Raspberry Pi 4 or 5 | A radio head and preliminary modem measurements are different uses. Neither Pi is an x86-64 host for this installer. |
| SDRplay RSP2 and RSPdx-R2 | The site reports receive use. The C8 receiver installation needs the vendor's Linux API 3.15.2 file and licence acceptance. The project cannot distribute that file. |
| Icom IC-PCR2500 and generic RTL-SDR | The Icom receive check is preliminary. The site reports an unsuccessful RTL-SDR trial. Neither is part of this exercise. |
| Yaesu FT-817 or FT-991A, Icom IC-7300 or IC-746PRO, Kenwood TS-590SG | C8 contains model files. None of these five files records a completed model test. A menu entry is insufficient evidence. |
| Separate USB adapters for control and PTT | C8 includes this option. The reported test did not use two physical adapters. |

A radio interface for a later, separately supervised bench exercise needs
hardware PTT, never voice-operated keying (VOX). A serial port can pulse a
control line as it opens. Software checks alone cannot exclude that pulse.

[Evidence and source files](07-evidence.md#hardware-and-setup) ·
[Known limits](04-limits.md) · [Guide](05-guide.md)
