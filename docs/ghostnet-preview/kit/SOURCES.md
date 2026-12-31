# Sources, downloads and licences

**Internal review draft**

## Sources

Each file in the kit is made from one file at one commit. [MANIFEST.txt](MANIFEST.txt) gives both. The PR1 papers are
taken as they are at the PR1 commit; only their links are changed, so that they open in this folder. The other papers are
from the supplement commit.

The papers were compared with these sources of candidate 10:

| Repository | Commit |
| --- | --- |
| mARScom-station (installer) | `2886adfae386644e652febaeff495ee874e6d628` |
| mARScom-web (screens) | `1d57279652bccc9238154a3d7931a184404af44c` |
| mARScom-apps (practice traffic) | `d778e605334058b355ddac5de43c040e496f440f` |
| mARScom-tutorials (lessons T02 and T04) | `bbea594e42cd0301621478c5e33ae781aa4199ee` |
| s2underground/GhostNet (address file, link only) | `7364b4155b5f881dd66803d5a5f05e644e5959b6` |

## Downloads that an installation still needs

The kit has none of these. The installer gets them from the internet. No size was measured.

| Download | From | Version fixed by |
| --- | --- | --- |
| Linux Mint 22.3, if the computer is set up new | Linux Mint | The release. Compare the checksum that Linux Mint publishes |
| Git, if it is missing | Mint and Ubuntu packages | Not fixed |
| mARScom-station, the installer | GitHub | The INSTALLER commit |
| mARScom, the index | GitHub | The INDEX commit |
| mARScom-apps, -network, -contracts, -web, -modem, -link | GitHub | `station-pins.txt` in the index |
| System packages: build tools, Python 3 with numpy, scipy and serial, SQLite, OpenSSL, zlib and Expat development files, ALSA tools, acl, codec2, libsndfile, SSH client, Node.js and npm | Mint and Ubuntu packages | Not fixed |
| chrony, bindfs, fuse3 | Mint and Ubuntu packages | Not fixed |
| Packages of the station screen | registry.npmjs.org | `package-lock.json` of mARScom-web, with checksums |

Source: `install.sh` at the installer commit, lines 77, 88 to 90, 273, 1193, 1237 and 1393. The system packages are not
fixed, so two installations on different days can have different system packages.

## Licences

| Material | State at the pinned commit | Decision |
| --- | --- | --- |
| mARScom-station, -web, -apps, -network, -modem, -link | A LICENSE file. The project gives GPLv3 | Not in the kit. Link only |
| mARScom (the PR1 papers and this supplement), -contracts, -tutorials | **No LICENSE file** | **Open, for Alex, before any distribution.** The kit holds text from mARScom only |
| GhostNet address file | The upstream README states CC BY-NC-SA 4.0 | Not in the kit, no row of it. Link only |
| System packages, npm packages, SDRplay software | Their own licences | Not in the kit |

The kit has no binary file and no font. The program that builds it is in the mARScom repository.
