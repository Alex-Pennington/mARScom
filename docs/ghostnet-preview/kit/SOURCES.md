# Sources, downloads and licences

Read [MANIFEST.txt](MANIFEST.txt) for the exact PR1 pages, supplementary papers, packaging files and SHA-256 values. The builder reads those three revisions separately. It resolves PR1 links to the local pages, and marks external links. The kit covers clean installation only.

| Material | Revision |
| --- | --- |
| Station installer | `f25da190e5c0b15fe6b62d602e18bcde226bed3a` |
| mARScom-web | `9f5f4ab70bd72145d74307f30b395896a2922229` |
| mARScom-apps | `35b6d11e3b077dcd24086b456fde0bea35d19c67` |
| Upstream file, link only | `7364b4155b5f881dd66803d5a5f05e644e5959b6` |

## Downloads outside the kit

Use a clean Mint 22.3 computer. Git, system packages, build tools, audio libraries and chrony come from operating system repositories. Their versions can change. The installer fetches the selected index and component sources from GitHub. The web build needs npm packages. The index pins the project components. See the [installer source](https://github.com/Alex-Pennington/mARScom-station/blob/f25da190e5c0b15fe6b62d602e18bcde226bed3a/scripts/install.sh). Size and installation time on the evaluator’s machine remain unknown.

## Licences and reporting

This draft contains project documents only. The licence for these papers remains Alex’s decision. The software, operating system packages and third-party drivers have separate terms and are not bundled. See [upstream attribution](../ADDRESSES.md#attribution). No GhostNet file or individual row is included. The approved private route and the person who will answer reports are also open decisions for Alex.
