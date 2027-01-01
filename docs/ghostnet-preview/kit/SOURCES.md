# Sources, downloads and licences

Read [MANIFEST.txt](MANIFEST.txt) for the exact PR1 pages, supplementary papers, packaging files and SHA-256 values. The builder reads those three revisions separately. It resolves PR1 links to the local pages, and marks external links. The kit covers clean installation only.

| Material | Revision |
| --- | --- |
| Station installer | `9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920` |
| mARScom-web | `ea68ebd6abc346cdaca9f2ee0f917460a0282edc` |
| mARScom-apps | `2f736c919c316416ea444131758dded96be08850` |
| Upstream file, link only | `7364b4155b5f881dd66803d5a5f05e644e5959b6` |

## Downloads outside the kit

Use a clean Mint 22.3 computer. Git, system packages, build tools, audio libraries and chrony come from operating system repositories. Their versions can change. The installer fetches the selected index and component sources from GitHub. The web build needs npm packages. The index pins the project components. See the [installer source](https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh). Size and installation time on the evaluator’s machine remain unknown.

## Licences and reporting

This draft contains project documents only. The licence for these papers remains Alex’s decision. The software, operating system packages and third-party drivers have separate terms and are not bundled. See [upstream attribution](../ADDRESSES.md#attribution). No GhostNet file or individual row is included. The approved private route and the person who will answer reports are also open decisions for Alex.
