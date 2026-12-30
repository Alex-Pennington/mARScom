# What the installation needs

This page is the list for ROADMAP.md step 2 item 10 (issue #60). It comes from reading files. No
program ran. No station was contacted. Section 4 and section 7 are proposals.

## Sources and words

A source is `short name:file:line`. The line numbers are correct at these commits.

| Short name | Repository | Commit |
| --- | --- | --- |
| `S` | mARScom-station | `0b95e0f6` (main) |
| `I` | mARScom (this repository) | `20ceec29` (main) |
| `W` | mARScom-web | `b9c869b4` (main) |
| `M` | mARScom-modem | `8441166b` (main) |
| `L` | mARScom-link | `12ae1a0b` (main) |
| `A` | mARScom-apps | `1791064e` (main) |
| `B` | greybeard-ale-public | `7b1393ca` (main) |
| `C` | phoenix_nest_mars | `f1e2d402` (the commit that the installer takes) |

The installer takes the commits in `I:station-pins.txt`. These are not always the commits in this table.

"Installer" means `S:scripts/install.sh`. "Stage" means a stage of the installer (0 to 10).

"Needed by" has these values:

- **All**: each operator.
- **Screen**: an operator who has a monitor at the station.
- **Radio**: an operator who connects a transmitter.
- **RSP**: an operator who uses an SDRplay receiver.
- **Pi**: an operator whose transmitter is on a Raspberry Pi.
- **Option**: an operator who selects this part.
- **Test**: only a person who tests the software.

Installed sizes: no file or log that was read gives a size. Each size is "not measured". The
installer refuses to start with less than 3 GB free in the home folder (`S:scripts/install.sh:214`).
A `--fresh` run needs 5 GB free (`S:scripts/install_fresh.sh:18`).

The logs of the fresh setups of 2026-12-27 are private and are not in a repository. They show that
stage 2 found each package already on the computer. Thus they give no package download, size or
download time. A full rebuild and the check after it took approximately 11 to 19 minutes on each
computer. A clean computer has not been measured.

## 1. Downloads

"Apt" means the package repositories of the operating system. The installer pins no apt package
version. No repository file states a licence or a separate integrity check for an apt package.

| # | What | From | Version pinned | Integrity check | Licence in the repo | Stage | Needed by | Without a network, supply | Size | Source |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| D1 | Operating system image: Linux Mint 22.3, or Ubuntu 24.04, x86_64 | Mint or Ubuntu | Release only | The stick procedure uses the published sha256 | Not stated | Before 0 | All | The image and its sha256 file, on the USB stick | not measured | `S:scripts/install.sh:208`; `B:docs/station-build-voror.md:588-600` |
| D2 | The installer (`install.sh`, or a mARScom-station checkout) | GitHub | No | None | GPL-3.0 | Before 0 | All | The checkout on the stick | not measured | `S:scripts/install.sh:67` |
| D3 | Apt package lists (`apt-get update`) | Apt | No | Apt | n/a | 2, 7, 9 | All | A local package repository with its index | not measured | `S:scripts/install.sh:472` (`work_2`) |
| D4 | `ca-certificates git build-essential cmake pkg-config` | Apt | No | Apt | Not stated | 2 | All | These packages and all their dependencies | not measured | `S:scripts/install.sh:79-81` (`PACKAGES`) |
| D5 | `libsqlite3-dev libssl-dev zlib1g-dev libexpat1-dev` | Apt | No | Apt | Not stated | 2 | All | As D4 | not measured | `S:scripts/install.sh:79-81` |
| D6 | `python3 python3-numpy python3-scipy python3-serial` | Apt | No | Apt | Not stated | 2 | All | As D4 | not measured | `S:scripts/install.sh:79-81` |
| D7 | `alsa-utils acl codec2` | Apt | No | Apt | Not stated | 2 | All | As D4 | not measured | `S:scripts/install.sh:79-81` |
| D8 | `openssh-client` | Apt | No | Apt | Not stated | 2 | All | As D4 | not measured | `S:scripts/install.sh:79-81` |
| D9 | `nodejs npm` (a `nodejs` that brings its own `npm` is accepted) | Apt | No | Apt | Not stated | 2 | All | As D4 | not measured | `S:scripts/install.sh:79-81`, `missing_packages` |
| D10 | `cage chromium libpam-systemd`; `kbd iproute2 procps` when missing. `chromium` must be the Linux Mint package | Apt (Mint) | No | Apt; the installer refuses a plan that removes a package | Not stated | 7 | Screen | The Mint packages. Ubuntu's `chromium` does not work | not measured | `S:scripts/install.sh:658` (`mint_chromium`), `:679` (`kiosk_packages`) |
| D11 | `bindfs fuse3` | Apt | No | Apt | Not stated | 9 | All without a records disk | As D4 | not measured | `S:scripts/install.sh:929`, `:967` (`work_store`) |
| D12 | `chrony` (it removes `systemd-timesyncd`) | Apt | No | Apt | Not stated | 9 | All | The package, and a local time source | not measured | `S:scripts/install.sh:1112` (`work_time`) |
| D13 | `libusb-1.0-0` | Apt | No | Apt | Not stated | 9 | RSP | As D4 | not measured | `S:scripts/install_receiver.sh:156` |
| D14 | `libsndfile1`. The installer installs it. The controller loads it for FLAC recordings | Apt | No | Apt | Not stated | None | Radio, RSP | Add it to the package set | not measured | `S:tools/gale_flac.py:31`; `S:.github/workflows/install.yml:262` installs it for tests |
| D15 | Index repository `mARScom` | GitHub, or `MARSCOM_GIT_BASE` | **No.** The first run takes `main` | Git object ids only | No LICENSE file | 3 | All | A bare `mARScom.git` with a `main` branch | not measured | `S:scripts/install.sh:507` |
| D16 | `mARScom-apps`, `-network`, `-contracts` | As D15 | Commit in `I:station-pins.txt` | Git commit id | apps, network: GPL-3.0; contracts: no LICENSE file | 3 | All | Bare `REPO.git` copies that hold each pinned commit | not measured | `S:scripts/install.sh:68`, `:503` (`work_3`) |
| D17 | `mARScom-web` | As D15 | Commit | Git commit id | GPL-3.0 | 3 | All | As D16 | not measured | `S:scripts/install.sh:68` |
| D18 | `mARScom-modem`; it holds `codec2` (LGPL-2.1) and `m110-modem` (GPL-3.0) | As D15 | Commit | Git commit id | GPL-3.0 | 3 | All | As D16 | not measured | `S:scripts/install.sh:68`; `M:third_party/m110-modem` |
| D19 | `mARScom-link`; it holds `openALE` (MIT) | As D15 | Commit | Git commit id | GPL-3.0 | 3 | All | As D16 | not measured | `S:scripts/install.sh:68`; `L:third_party/openALE/LICENSE` |
| D20 | `mARScom-station`, only when `install.sh` runs alone | As D15 | Commit | Git commit id | GPL-3.0 | 3 | All who do not have a checkout | As D16 | not measured | `S:scripts/install.sh:71` |
| D21 | `phoenix_nest_mars`, for the Pi helper programs | As D15 | Commit `f1e2d402` | Git commit id | GPL-3.0 | 8 | Pi | A bare copy that holds that commit | not measured | `S:scripts/install.sh:84`, `:311` (`radio_side`) |
| D22 | npm packages: 231 in the lock file; 5 are used at run time, 226 only to build or test | `registry.npmjs.org` | Yes, by the lock file | Lock file integrity value for each package | In the lock file: MIT 209, ISC 8, Apache-2.0 8, BSD 4, other 2 | 5 | All | A filled npm cache. A `--fresh` run downloads it before it removes anything (mARScom-station #131) | not measured | `S:scripts/install.sh:539` (`work_5`); `W:package-lock.json`; `W:package.json:9` |
| D23 | Fonts: IBM Plex Mono | Inside `mARScom-web` | With the commit | Git commit id | OFL (`W:src/assets/fonts/OFL.txt`) | 3 | All | Nothing more | not measured | `W:src/assets/fonts/` |
| D24 | SDRplay API 3.15.2 installer file | SDRplay. The operator downloads it | Yes, 3.15.2 | sha256 in the installer | Vendor licence; not to be redistributed | 9 | RSP | The operator's own copy. A USB stick must not carry it | not measured | `S:scripts/install.sh:106`, `:191`; `B:docs/terminal-plan.md:385` |
| D25 | MELPe source | The operator's own copy | No | Only a name in `CMakeLists.txt` | Private; not in a repository | 9 | Option | The operator's own copy | not measured | `S:scripts/install.sh` (`check_0`); `S:scripts/install_modems.sh:229` |
| D26 | Tool to load the GPS board firmware (`arduino-cli` or the IDE, and the `renesas_uno` core). The sketch is in the repo | Arduino | No | None | Not stated | None; manual | Option (GPS board) | The tool and the core, or a board that is already loaded | not measured | `S:tests/test_gps_pps_firmware.py:241-248`; `S:scripts/install.sh:1128`, `:1164` |
| D27 | Raspberry Pi: operating system image and apt packages (`git sox alsa-utils libhamlib-utils gpsd gpsd-clients pps-tools chrony rsync`) | Raspberry Pi and Debian | No | Apt | Not stated | None; manual | Pi | A prepared card | not measured | `C:stations/draws-pi/CHECKLIST.md:27`, `:65` |
| D28 | `phoenix-wwv` (WWV time decoder) | GitHub | No | None | Not stated here | None; manual | Option (RSP) | A built copy | not measured | `S:docs/install-from-scratch.md` section 2, step 49 |
| D29 | `librtlsdr-dev`. The installer builds without RTL-SDR | Apt | No | Apt | Not stated | None; manual | Option (RTL-SDR) | As D4 | not measured | `S:scripts/install_receiver.sh` (`-DGALE_RTLSDR=OFF`) |
| D30 | Browsers for the screen tests (Playwright). `npm ci` installs the package, not the browsers | Playwright | By the lock file | Not stated | Apache-2.0 | None | Test | Not needed by an operator | not measured | `W:package.json` |
| D31 | Test computers: `openssh-server`, container images `ubuntu:24.04` and `linuxmintd/mint22.3-amd64` | Apt, Docker Hub | Image tag only | None | Not stated | None | Test | Not needed by an operator | not measured | `S:.github/workflows/install.yml:63`, `:119-121` |

The installer finds no model file, and no other firmware, to download.

## 2. Values for Gangleri or Har in shared programs and defaults

| # | Value | Where | Effect on a general computer | What the general computer needs | Source |
| --- | --- | --- | --- | --- | --- |
| H1 | Default schedule host is `gangleri`; default schedule path is `greybeard-ale/local` | Controller | None with the shipped table, which names no schedule. A table that names one makes the controller copy it from that host | Default `local`, or no default, and the operator's own schedule | `S:tools/gale_rx.py:247`, `:2700` (`refresh_schedule`); `S:plans/services/amateur.json` |
| H2 | At a power shutdown the controller turns off the radio head only when the store folder name is `har` | Controller | A Pi head on another computer stays on | A setting, not a host name | `S:tools/gale_rx.py:8541` |
| H3 | Station names `gangleri` and `har`, fixed, in test and engineering tools | `tools/` | The tools refuse other names. The installer does not use them | Nothing for an operator | `S:tools/leg_stop.py:13`; `S:tools/station_read.py:61`; `S:tools/*_leg.py` (`PAIR`) |
| H4 | The deploy tools accept only the two names | Deploy | No use for a member | Use the installer | `S:tools/fresh_station.py:73` |
| H5 | Profile `gangleri`: fixed serial port name, card name, store name, CPU limits, audio group | `install_rx_sched.sh` | Not used by the installer | Explicit options | `S:scripts/install_rx_sched.sh:136-137` |
| H6 | Default sound card name `CODEC` (the card of the SCU-17 interface) | Controller, stage 9 | Another card has another name | The card that the computer finds. `radio_install.py` writes it | `S:tools/gale_rx.py:242`; `S:scripts/install_modems.sh:323` |
| H7 | Loopback sound card name `Draws857` | Pi head setup | The name is made by the helper files, but it names one radio | A neutral name | `S:scripts/station_radio.py:251` (`head_conf`); `C:stations/draws-pi/config/snd-aloop.conf` |
| H8 | Sound card group: `scu17-audio` on one station, `audio` on the other and by default | Tools | `radio_install.py` uses `audio` | The group of the operator's card | `S:tools/radio_install.py:696`; `S:tools/eng_takeover.py:238` |
| H9 | SCU-17 USB ids, and the fixed port name for its PTT interface | Controller, keying service, radio setup | Another interface needs its own PTT port in the radio table | Ports by their `/dev/serial/by-id/` names | `S:tools/gale_key.py:204-206`; `S:scripts/station_radio.py:47` |
| H10 | Serial numbers: the CAT interface, the SDR receiver (default: the first found), the tuner adapter, and one data disk | Settings, scanner, disk script | The disk script works on one disk only | Each number found by a read-only look. No disk script | `S:tools/gale_rx.py:242`; `S:src/ale_scan.cpp:78`; `B:scripts/store_first_run.sh:11` |
| H11 | Receiver defaults: input `H` (RSP2) or `A` (RSPdx) and gain values set for one antenna | Scanner | Another antenna can be on another input | `sdrInput` from the station values; gain per station | `S:src/ale_scan.cpp:79-83`; `S:src/rsp2_record.h:62` |
| H12 | WWV program path in the home folder that holds one build id | Scanner, health | Without that path there is no WWV clock | A fixed install path, or no WWV | `S:examples/scripts/ale_scan_alpha.sh:105`; `S:tools/station_health.py:23` |
| H13 | Overflow decode engine through the SSH host alias `ale-overflow` | Scanner launcher | None: the installer sets the value empty | Nothing | `S:examples/scripts/ale_scan_alpha.sh:138`, `:385`; `S:scripts/install_receiver.sh:90` |
| H14 | Rule that keeps the desktop audio off the SCU-17 was made for one station. The installer does not install it | Desktop computer | With `--keep-desktop` the desktop can hold the radio's card | A rule for the operator's card | `S:tools/wireplumber/51-greybeard-scu17-off.lua:14` |
| H15 | Messages that name scripts that are not public (`deploy_gangleri.sh`) | Engine launcher | The operator cannot do what the message says | Messages that name the installer | `S:scripts/ale_engine_station.sh` |

The installer itself uses the account that runs it. It holds no station user name or host name. It
uses fixed local ports (the screen, the core, the engine, the modem and the audio stream). A general
computer must have them free (`S:scripts/install.sh:93`; `S:scripts/station_values.py:36`;
`S:tools/gale_rx.py:283`; `S:scripts/install_modems.sh:23`).

## 3. Values that the person must give

"Find" says whether the computer can find the value with a read-only look. The files are in the
directory that the operator gives with `--station-files` (`S:scripts/station_values.py:67`,
`PLACES`). "Check" is the check that the installer has now.

| # | Name | Kind | Who knows it | Find | Check now | Source |
| --- | --- | --- | --- | --- | --- | --- |
| V1 | Station call (`appliance.conf`, or the screen) | Identity | Operator | No | Form of a call; a later run does not replace it | `S:scripts/station_values.py:46`, `:157` |
| V2 | Own address of each service (`identity/SERVICE/own_address.txt`) | Identity | Operator, service | No | Form; must match the service's call pattern | `S:scripts/station_values.py:47`, `check` |
| V3 | Own STANAG 5066 node address | Network address | Operator, network | No | Hexadecimal range | `S:scripts/station_values.py:48` |
| V4 | 5066 peers (`peer/SERVICE/peer_5066_addresses.txt`) | Network addresses | Network | No | One call and address per line. Missing peers give no message (mARScom-station#114) | `S:scripts/station_values.py` (`check`) |
| V5 | Address book (`book.csv`) | Records | Operator | No | Columns; the service has a table | `S:scripts/station_values.py:52` |
| V6 | Channel plan (`core-channels.csv`) | Channels | Operator, network | No | Columns, name and label form | `S:scripts/station_values.py:53` |
| V7 | Service tables and channel tables (`services/`, `channels/`); public defaults are shipped | Rules of a service | Service, operator | No | The controller's own loader; the licence check stays with the operator | `S:scripts/station_values.py:177`, `:218`; `S:docs/install-from-scratch.md` step 31 |
| V8 | Radio model (name of a data file) | Hardware | Operator | No. No radio family reports its model | The model is in the list and can transmit; the radio answers one read | `S:tools/radio_install.py:106`, `:131`, `:268` |
| V9 | Radio table (`radios.json`, `radios/`) | Hardware | Operator | Partly: ports and card | The controller's table loader | `S:scripts/station_values.py` (`run_loaders`) |
| V10 | CAT port | Device | Operator | Yes, when one port can be it | Name under `/dev/serial/by-id/`; interface 00 | `S:tools/radio_install.py:220` (`choose_ports`) |
| V11 | PTT port | Device | Operator | Yes, when the CAT port's device has a second interface | Not the CAT port | `S:tools/radio_install.py:220` |
| V12 | PTT line, `rts` or `dtr` | Wiring | Operator, radio manual | No. There is no default | Required for a transmitter; two files must agree | `S:scripts/station_values.py` (`check_radio`) |
| V13 | Sound card of the radio | Device | Operator | Yes, when one USB card records and plays | Card name, not a number | `S:tools/radio_install.py:254` (`choose_card`) |
| V14 | Radio menu settings (CAT speed, data input, PTT source) | Radio setting | Operator | No. The computer can only test that the radio answers | One CAT read | `S:docs/install-from-scratch.md` step 36 |
| V15 | Antenna ports of the tuner, and tuner adapter (`ldg-tuner.conf`) | Hardware | Operator | Adapter ids yes; antennas no | Form of each value; refuses the SCU-17 as tuner port | `S:scripts/station_values.py` (`check_radio`) |
| V16 | Receiver input (`sdrInput`) | Wiring | Operator | No | One of the four letters | `S:scripts/station_values.py` (`no_table`) |
| V17 | Monitor at the station (`--screen`) | Choice | Operator | Partly: a connected display | Value is `monitor` or `none`; the script asks in a terminal | `S:scripts/install.sh:664` (`screen_plan`) |
| V18 | Keep the desktop (`--keep-desktop`) | Choice | Operator | No | None | `S:scripts/install.sh` (stage 1) |
| V19 | SDRplay file and licence acceptance | File, legal | Operator | No | File present, sha256, both options | `S:scripts/install.sh:191` |
| V20 | MELPe source directory | File | Operator | No | Name in `CMakeLists.txt` | `S:scripts/install.sh` (`check_0`) |
| V21 | Local time server (`chrony/timesync.conf`) | Network | Operator | No | Only `server` lines | `S:scripts/station_values.py:51` |
| V22 | Idle CPU limits (`health/idle-cpu.json`) | Limits | Operator | No | JSON form. The sampler has no default | `S:scripts/station_values.py` (`check_radio`) |
| V23 | Pi head: login settings and the Pi's host key (`draws/upstream.env`, `draws/pi_known_hosts`) | Network, key | Operator | No. The design does not trust a key on first use | Both present, three names set | `S:scripts/station_values.py` (`check_head`) |
| V24 | RAM outbox mount file (optional) | System | Operator | No | Text only | `S:scripts/station_radio.py` (`tx_mount`) |
| V25 | Account password for `sudo` | Login | Operator | No | `sudo` works; `--fresh` needs `sudo` without a password | `S:scripts/install_fresh.sh:131` |

## 4. The old USB stick, the guided setup and the image builder (proposals)

The brief names a branch `codex/portable-station-from-suite` of greybeard-ale-public. That branch is
not in the local clones, in the copy on Saga or on GitHub. This table uses the `main` branch of
greybeard-ale-public, and the current suite.

| # | Part and what it does | Where | State | Proposal | Reason |
| --- | --- | --- | --- | --- | --- |
| U1 | Installer-only stick: a plain Mint image, checked with sha256 | `B:docs/station-build-voror.md:44`, Finding 1 | Procedure only | Use again | It is the smallest start, and it has no station data |
| U2 | Ventoy stick with a persistence file that is a copy of one station | `B:docs/station-build-voror.md:429-480` | Complete for one station | Drop | It copies one station's identity, keys and network data |
| U3 | `become_alpha.sh`: makes a fresh Mint into that station, offline, from the stick | `B:examples/scripts/become_alpha.sh:12`; `S:examples/scripts/become_alpha.sh` | Complete for one computer; receive only | Drop | It refuses every other computer and disk |
| U4 | Offline package set on the stick (`debs/`, `Packages`, `SHA256SUMS`) | `B:examples/scripts/become_alpha.sh:12` | Partial: it failed once, was fixed, and the fix was tested with the network cut (Finding 3, `B:docs/station-build-voror.md:760`) | Change | Keep the local repository method; build the set from the installer's list |
| U5 | `station_setup.sh`: guided stages that say DONE, TODO or BLOCKED and ask before each change | `B:examples/scripts/station_setup.sh:4-40`; `S:examples/scripts/station_setup.sh` | Complete for one station | Change | Keep the pattern; its stages hold one station's facts |
| U6 | `store_first_run.sh`: formats and mounts the data disk after two questions | `B:scripts/store_first_run.sh` | Complete for one disk | Change | The safety checks are good; the disk identity is fixed |
| U7 | Image builder: makes a bootable Ubuntu 24.04 disk image with two root slots | `B:scripts/build_image.sh:4`; `B:image/mkosi.conf:10`; `B:image/mkosi.repart/` | Partial: a prototype tested in a virtual machine only | Change | The image is Ubuntu, not Mint, and starts the old terminal screen (`B:docs/factory-image.md:7`) |
| U8 | Image checks: boot check, self check, capture repair, host keys for each unit | `B:image/mkosi.extra/opt/greybeard-ale/libexec/` | Partial | Change | Useful for an image; unit names must match the installer's |
| U9 | Update over SSH to the second root slot | `B:scripts/push_update.sh` | Partial | Drop for members | It needs our build computer and our key |
| U10 | Appliance profiles for the image builder | `B:scripts/image_profile.py`; `B:docs/factory-image.md` | Complete as a tool | Drop unless the image path is chosen | The USB installation does not need it |
| U11 | Image tests in a virtual machine | `B:scripts/test_image_qemu.sh`; `S:integration/scripts/test_image_qemu.sh` | Complete for the prototype | Use again | They test without hardware |
| U12 | Old installers: core, screen kiosk, GPS unit | `B:scripts/install_core.sh`, `install_gale_kiosk.sh`, `install_gps_unit.sh` | Complete for a remote deploy | Drop | Installer stages 4, 7 and 9 replace them |
| U13 | `install_gale_key.sh` and `radio_install.py`: keying service and radio setup | `S:scripts/install_gale_key.sh`; `S:tools/radio_install.py` | Complete for tested models | Use again | They have `--dry-run`, JSON output and refuse before a change |
| U14 | Station value check (`station_values.py check`) | `S:scripts/station_values.py` | Complete | Use again | One validator for a setup tool (issue #65) |
| U15 | Read-only finders: sound cards, radio check, devices | `S:tools/alsa_inventory.py`, `audio_setup.py`, `radio_identify.py`, `station_devices.py` | Complete for our station types | Change | Use them to fill the setup screen |
| U16 | First screen: the SETUP form for the station call | `W:src/screens/Setup.tsx`; `A:appliance/forms/SETUP.form` | Complete for the call only | Change | It must lead the other values of section 3 |
| U17 | Member tester setup: remote access for our tests | `B:deploy/tester-pc/marscom-setup.sh.in`; `B:deploy/tester-card/` | Complete for testers | Drop | It opens remote access and does not install a station |
| U18 | The handoff plan "USB to first transmission" (ten steps) | `I` branch `handoff/usb-first-transmission-59` | Plan only | Change | Input for ROADMAP step 2 item 11; it is not approved rules |

The private repository greybeard-ale records that one member stick was refreshed with these parts
(merge `7b75c3ca`). That stick was not read.

## 5. Manual steps after the installer ends

In this order. The installer prints some of these at its end (`S:scripts/install.sh:1587`, `finish`).

1. Restart the computer. The desktop goes away, a GPS group takes effect, and the port rules apply.
2. If the station values did not give the call, give it on the screen.
3. Give the own address of each service, if the values did not. Without it each send is refused.
4. Check the channels against the licence. Enter the address book and channel plan if the values did not.
5. An operator who ran `install.sh` without station files: add the role channel rows, and give the
   5066 peer map (mARScom-station#114).
6. Radio: if the values held no transmitter, run `radio_install.py` (without `--build`).
7. Radio: set the radio's menus (CAT speed, data input, PTT source). Give the radio's sound card a
   group, and keep desktop audio off it.
8. Radio: switch the radio off, or connect a dummy load. Then run
   `sudo systemctl enable --now gale-key gale-key-approver`.
9. Radio: run `sudo systemctl enable --now gale-appa-tx`. It makes audio only. Without it each 5066
   ARQ message fails, and the screen blames the far station (mARScom-station#121).
10. Radio: do the steps on the screen: dummy load, PTT test, on air. A person confirms each one
    (`S:docs/gale-tx.md`).
11. Radio: grant ALE answer for each service that must answer without the operator.
12. Pi head: add the station's public key to the Pi. Make the Pi's `tx-enabled` file only when
    transmit is wanted.
13. Receiver: if the SDRplay file was not given, run the installer again with it.
14. GPS board: load the firmware, then run the installer again.
15. Screen from another computer: install an SSH server and add the key.
16. Options: WWV program, MELPe source, idle CPU limits, local time server, tuner file.

## 6. What could not be found or decided

- The branch `codex/portable-station-from-suite` was not found.
- The content of the old member stick was not read. Only scripts and notes about it were read.
- The installed size on a clean computer. For the download size, see section 8.
- The full apt dependency set for a clean Mint 22.3 computer.
- Whether a clean Mint 22.3 has `libsndfile1` already. The installer does not ask for it.
- The licence of each apt package and of the index and contracts repositories.
- The integrity check for the source repositories is the git commit id only. No signature is checked.
  The first index fetch is not pinned.
- The minimum memory (ROADMAP step 4 item 10).
- The two kernel settings for the SDR receiver are not in a public repository
  (`S:docs/install-from-scratch.md` step 18).
- Which radios besides the tested model can be offered (ROADMAP step 4 item 11).

## 7. Proposal: the test installation on a clean computer

**Computer.** A virtual machine on an x86_64 host that is not a station (Munin has KVM). Give it an
empty disk of 32 GB or more, 4 CPUs and 8 GB of memory. These are first values and are not measured.
Give it no radio, receiver or serial device. A virtual machine cannot test the monitor screen, the
USB devices or the sound card. Test these later on one spare PC with a monitor.

**Steps.**

1. Get the Linux Mint 22.3 image. Check its published sha256. Install it with one user account.
2. Save a snapshot of the clean machine.
3. Record the installed packages (`dpkg-query -W`) and the used disk space.
4. Copy the installer. Run `scripts/install.sh --dry-run`. Keep the output.
5. Run `scripts/install.sh --screen none`. Record the time of each stage.
6. Record the new packages, their sizes, the download sizes (`/var/log/apt/history.log`), the npm
   cache size and the disk space. These fill the "not measured" cells.
7. Run the installer a second time. It must change nothing. Run `scripts/install.sh --verify`.
8. Run it with invented station values (`--station-files`). Never use a real call or channel.
9. Run `integration/scripts/test_install_fresh.sh` with `MARSCOM_DISPOSABLE=1` on a second copy of
   the snapshot. It changes the computer.
10. Offline run: go back to the snapshot. Cut the network. Supply a local apt repository, bare
    source copies (`MARSCOM_GIT_BASE`) and the npm cache. Record each failure. Do not use GitHub
    Actions.
11. Confirm that stage 10 reports transmit locked. No step of this test keys a radio.

**Pass:** steps 5, 7 and 11 pass with a network, and step 10 gives a full list of what is missing.

## 8. Internet needs and broken downloads, measured

Virtual machines with Linux Mint 22.3 on Munin, 2026-12-29. The slow and broken lines were made in software. No real slow
line was used.

### What a plain install downloads

One complete install of candidate 7, with a record of all connections:

| Address | Data | What | Check |
|---|---|---|---|
| `archive.ubuntu.com`, `security.ubuntu.com`, port 80 | 79.0 MB | Package lists 12.9 MB and 377 packages 65.7 MB | apt signatures |
| `github.com` | 34.6 MB | The sources of 7 repositories, and the person's own copy of mARScom-station | Git commit id, pins |
| `registry.npmjs.org` | 24.85 MB | 181 packages | Hashes of the lock file |
| `packages.linuxmint.com` | 2 kB | Package list | apt signatures |

The system itself also uses a time server and `connectivity-check.ubuntu.com`. Nothing comes from pip, and cmake downloads
nothing. The downloads for a monitor, a receiver and a transmitter on a Pi were not measured.

### When the line breaks, candidate 8

Each time is from the break to the message "The internet connection broke. The download of ... did not finish. You can
start the setup again." The rows with "start of the run" count from there.

| Download | Line gone | Silent line | The same command again |
|---|---|---|---|
| Package lists | 292 s, start of the run | 658 s, start of the run | Not run |
| Packages | 163 s | 334 s | Finished, `--verify` 0 |
| Sources | 133 s, earlier code | 341 s, earlier code | Finished after "gone", `--verify` 0; not run after "silent" |
| npm packages | 141 s | About 13 minutes, calculated | Finished after "gone", `--verify` 0; not run after "silent" |

- Three breaks of 30 s during the npm packages: the setup continued by itself and finished.
- 100 kB/s: all system packages arrived in 865 s, and all npm packages in 284 s, without an error.

### When the line breaks during an update of a working station

| Command | Running programs | `--verify` of the old release | The same command again |
|---|---|---|---|
| `--fresh` | Not changed | Passes | Finished |
| Normal update to a new version | Not changed | **Fails** until the update is completed (mARScom-station #155) | Finished |

The second row is candidate 8. In candidate 9 a normal update downloads all sources before it changes one.

### Not tested

A power cut during a download, a silent line during the npm packages with the final code, and a break during `--fresh` on a
clean computer.
