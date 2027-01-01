# Which computer can I use?

**PR1 · Draft support list · Candidate 12 · 1 January 2027**

The test uses **one spare computer and no radio**. Use the desktop browser. A computer that passes the first checks can
still fail in a later step.

## Check before you install

| Item | Requirement for this test |
| --- | --- |
| Computer | A spare Intel or AMD computer. `uname -m` must show `x86_64`. A keyboard, and a display that is at least 1280 pixels wide |
| System | Linux Mint **22.3** or Ubuntu **24.04**, with systemd, a desktop and a browser. The clean installation was tested on Mint 22.3 only |
| Tools | Git and Python 3 |
| Account | A normal user who can run `sudo`. Run the installer as that user, not as root |
| Storage | At least **3 GiB free in the home folder** for the first check. With candidate 10 the installation used about 1.5 GB. It is not measured for candidate 12 |
| Network | A working internet connection. Do not use a computer that needs a cellular modem: the installation disables ModemManager |
| Material | A backup, the two exact commits, the guide, and a private way to return the form |
| Connections | Disconnect radios, keying and control interfaces, radio sound devices and remote radio heads. No receiver and no antenna are needed |

There is no minimum for the processor or the memory. Reports from real computers decide it.

The station monitor, which replaces the desktop, works on Linux Mint only. It is not part of this test: select
**Local browser**.

The [public devices page](https://marscom.app/devices) names more equipment and older Linux versions. Use the list
above for this test.

## Radios, for information only

These lines are **not** permission to connect a radio in this test.

| Equipment | What is known |
| --- | --- |
| Yaesu FT-897D by USB, Mint 22.3 | Development station Gangleri. The station run used this radio, into a dummy load. The tone of Station Setup used it with candidate 11 |
| Yaesu FT-857D with a Raspberry Pi radio head, Mint 22.3 | Development station Har. The station run used it, into a dummy load. A direct USB connection of this model is not tested |
| 34 more models of Yaesu, Icom, Kenwood and Elecraft | Nobody tested them on a real radio. The setup can transmit only with the FT-817, FT-857, FT-857D, FT-897 and FT-897D, and it marks the first four "not tested on a real radio". It lists all other models under "These radios are not supported to transmit", without that mark, and refuses them as the transmitter |
| Icom IC-PCR2500 | Receiver. Its file has the mark "tested" |
| SDRplay receivers | They need the vendor's Linux API 3.15.2 and its licence. The project cannot distribute that file |
| Raspberry Pi | A radio head only. The installer does not run on it |
| Separate USB adapters for control and PTT | The setup permits them. Not tested with two real adapters |

A later bench test with a radio needs a hardware PTT line, not voice-operated keying (VOX). A serial port can pulse a
control line when a program opens it. Software cannot exclude that pulse.

[Evidence and source files](07-evidence.md) · [Known limits](04-limits.md) · [Guide](05-guide.md)
