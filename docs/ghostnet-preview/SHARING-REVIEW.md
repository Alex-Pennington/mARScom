# What could accompany a no-radio evaluation?

**Candidate 12 · [#162][i162] · Internal decision draft · Hold all invitations and downloads**

Alex can keep any item out of the preview. The records below do not establish that he alone can grant new rights over any complete package. Public access tells us where to inspect an item. It does not settle who may redistribute it.

**Proposed limited trial.** Consider only a fixed set of papers and directions to obtain the pinned sources separately, after the decisions below. Keep third-party material at its source. **Wider publication** needs a separate decision on the final page, media, software, recipients and notices. Neither step is approved.

## Decisions for Alex

1. **Papers.** Identify contributors and confirm control of the PR1 pages, supplement, forms, builder and proposed web copy. Choose terms for the named evaluation copies, any edits and later public use separately. The [kit’s licence note][scope] leaves this open.
2. **Install path.** Decide whether to point evaluators to the exact checkouts after reviewing the index, contracts, embedded software and reference PDFs. Keep binaries, archives and mirrors out. Leave USB packaging with [#62][i62].
3. **Media.** Keep placeholders until a matching cut, voice and image provenance, captions, printable output and privacy review are recorded. Decide separately about linking, embedding and distributing each file.
4. **Release record.** For [#136][i136] record the approved filenames, hashes, credits, notice locations and allowed audience in a new manifest if anything changes. For [#140][i140] record the decision, date, approver, scope and unresolved exceptions per row. Until then the proposed page offers no files, application route or endorsement.

## How to read the inventory

**Project** means the named mARScom team. Git records Alex Pennington as author of all nine pinned commits and the four index and document revisions below. That identifies the commit author, leaving individual file authorship and assignments unverified. **?** means Alex’s sole authority is unconfirmed. **Mixed** means project and external material. **T** identifies outside contributors or separate terms. Keep their terms and verify the intended use. A missing text is a gap in the checked tree, not a finding about ownership.

### Project sources and installer

[Kit definition][kit] `ghostnet-preview-c12-draft-1` at `ad42223d` selects index `495d6b6b`. [Pin list][pins] gives the nine full revisions in row order. Each source link names the repository and commit. The installer uses the [station checkout and six component repositories][fetch] in its [download loop][loop]. Audit and Harness occur in the index only for this route. Hold the installer and source links on the proposed page until reviewed. Never fold these trees into the papers.

| Pin and repository | Part | Author group / authority | Licence text found | Acquisition |
| --- | --- | --- | --- | --- |
| 1 · [station][station] `9dcfd5e77c` | Station and installer | Project / ? | [GPL v3, LICENSE][stationL] | Checkout |
| 2 · [web][web] `ea68ebd6ab` | Browser screen | Mixed / T | [GPL v3, LICENSE][webL] | Fetched |
| 3 · [network][network] `6750ad01f3` | Routing and delivery | Project / ? | [GPL v3, LICENSE][networkL] | Fetched |
| 4 · [apps][apps] `2f736c919c` | Application and API host | Project / ? | [GPL v3, LICENSE][appsL] | Fetched |
| 5 · [link][link] `91a129c757` | Link layer and ALE | Mixed / T | [GPL v3, LICENSE][linkL] | Fetched |
| 6 · [modem][modem] `72a898d52a` | Waveforms and DSP | Mixed / T | [GPL v3, LICENSE][modemL] | Fetched |
| 7 · [audit][audit] `a811e823db` | Offline audit records | Project / ? | [GPL v3, harness/LICENSE][auditL] · scope outside folder open | Index only |
| 8 · [contracts][contracts] `839d7be813` | Interface contracts | Project / ? | [GPL v3, v1/LICENSE][contractsL] · scope outside folder open | Fetched |
| 9 · [harness][harness] `1f54b55a93` | Live test harness | Project / ? | [GPL v3, LICENSE][harnessL] | Index only |

The nine texts compare byte for byte. For any proposed copy check [GPL v3 §§4–6][gpl] for notices, licence, warranty language, dated changes and corresponding source for object code. The text alone does not tell us the version choice of every file. For example, [ale_link.cpp][spdx] explicitly says GPL-3.0-or-later. Preserve each actual header.

### Separate terms within the installation

| Part and evidence at the pins above | Credited source / authority | Treatment to review |
| --- | --- | --- |
| [openALE receive code][ale], upstream `1f0fb89a` plus documented changes | PC-ALE 2.0 and openALE contributors, including Alex and dl3hc / T | Keep [MIT copyright and permission notices][mit] and local change history. Track Charles Brain’s LinuxALE Golay table separately under the GPL reference. Confirm exact terms before extracting it. |
| [m110-modem][phoenix] | Phoenix Nest LLC / T, representation unverified | [Import record][imports] gives modem `9f73309` and Codec 2 `19571e0a`. README states GPL-3.0-or-later. Retain [GPL v3 text][ml] and individual headers. |
| [Codec 2][codec] inside m110-modem | David Rowe and contributors / T | Check [LGPL 2.1 §6][lgpl] for credit, licence, modifications and relinking options against the actual build. [DemodFSK][ldpc] credits Matthew C. Valenti under LGPL 2.1 or later. [KISS FFT][kiss] credits Mark Borgerding. Preserve its notice, conditions, disclaimer and non-endorsement clause. |
| [m110b-appc receiver][appc] | Author unconfirmed / ? | [Extraction record][origin] leads to greybeard-ale-public `9e790b61`. No component-wide licence file found. [One benchmark][turbo] says GPL-3.0-or-later. Confirm origin and coverage of the receiver itself before reuse. |
| [CISA guides][cisa] in the [station map][map] | CISA and any included contributors / T | NIFOG 2.02 and AUXFOG 1.1 have source URLs and hashes. Verify the PDF contents and credits separately. No standalone rehosting. Resolve the copies already in the install path before sharing that path. |
| [IBM Plex Mono][ibm] | IBM Corp. / T | Check the built output for the [SIL OFL 1.1 notice, copyright and reserved name][ofl]. |
| [System packages][fetch], [clock service][time] | Mint and upstream maintainers / T | Obtain separately. Versions vary. Capture the actual package list and copyright files before considering copies. Optional hardware drivers stay outside this trial. |
| [Web build][webbuild] and [npm lock][npm] | Package contributors / T | 231 non-root lock entries including development and optional entries. Metadata lists 209 MIT, 8 ISC, 8 Apache-2.0, 2 BSD-2-Clause, 2 BSD-3-Clause, 1 MIT-0 and 1 CC-BY-4.0. [React and React DOM 18.3.1][react] list MIT. Check actual shipped files, authors, attribution, licence and NOTICE files before distributing a build. |

### Papers, cards and outside material

| Item and revision | Credited source / authority | Proposed treatment |
| --- | --- | --- |
| Index `495d6b6b`, [PR1][pr1] `25b13a6a`, [supplement][cards] `2ff2e09a`, [kit pages][files] `ad42223d`, [privacy draft][review] `415b5547` | Project / ? | No root licence found at these revisions. The 19 mapped inputs cover START, nine PR1 files, six supplement files and three other kit pages. Only blank forms could travel with a future document kit. Keep completed [report pairs][report] private. Review new web text separately. |
| [Guide sources][deck] `545585b0` and [Apps][card] / [Web][mirror] copies | Project, derived from greybeard-ale-public / ? | 47 English and 47 simplified English source files per checked tree. [Apps PR #67][apps67] covers 37 changed pairs. The [C12 review][pr1] still calls for a human read. Confirm exactly which revisions will print. No approved print export or separate card licence identified. |
| [External attribution][addr] `7364b415` | S2 Underground / S2A1 as credited there / T | Source link only, subject to page review. The note identifies CC BY-NC-SA 4.0. Preserve attribution and check noncommercial, share-alike and change notices before any future reuse. Exclude rosters, logos, codeplugs and external guides. |

### Video, narration and images

The [tutorial sources][series] at `545585b0` and [player catalogue][catalog] at `907e1bd3` identify **Candidate 11**. No general media grant was found in either tree. Keep all videos outside the kit. Withhold links and embeds for C12.

| Item | Credited source / authority | Review finding |
| --- | --- | --- |
| [Meet mARScom][meet] | Tutorials team, Web and Apps / ? | Local screen captures and editorial graphics. Review each capture and all overlays again on the selected build. |
| [Your First Five Minutes][walk] | Tutorials team / ? | The restart shown is of the core only. A viewer still needs the full computer restart in the papers. |
| [Become an Alpha Tester][alpha] | Tutorials team / ? | Invented report example. [Future invitation wording][invite] needs revision before any link. Invitations remain closed. |
| [T02][t02], reused artwork, audio and captions | Tutorials team, gale-web-tutorials image source and Sound synthesis / T or unknown | C10 simulator prototype. Verify rights to both technician images at `43a9a96a`, the voice output, edits and captions. No separate clips, audio or screenshots. |
| [Barlow][barlow], [Plex Sans][sans], [Plex Mono][mono] | Barlow Project Authors and IBM / T | Keep the OFL 1.1 texts with any supplied font files and check reserved names. These notices do not cover the films. |

**Checks performed.** Compared the three MP4 Git objects across the two tutorial revisions. Each matched its counterpart. English SRT and player VTT wording matched after removing timing, numbering and whitespace differences (26, 47 and 32 cues respectively). Screened the 19 paper inputs and caption text for identifiers and endorsement language and sampled the [six review frames][frames] with OCR. No private contact or positive GhostNet endorsement surfaced in that limited check. [START][start] expressly disclaims endorsement. A human still needs to inspect all frames, narration, metadata, print proofs and final links. The checks do not clear the media or the software for release.

[i62]: https://github.com/Alex-Pennington/mARScom/issues/62
[i136]: https://github.com/Alex-Pennington/mARScom/issues/136
[i140]: https://github.com/Alex-Pennington/mARScom/issues/140
[i162]: https://github.com/Alex-Pennington/mARScom/issues/162
[kit]: https://github.com/Alex-Pennington/mARScom/blob/ad42223d46cc986390e60266c622b80f561c762f/docs/ghostnet-preview/kit/kit.json#L1-L14
[files]: https://github.com/Alex-Pennington/mARScom/blob/ad42223d46cc986390e60266c622b80f561c762f/docs/ghostnet-preview/kit/kit.json#L22-L118
[start]: https://github.com/Alex-Pennington/mARScom/blob/ad42223d46cc986390e60266c622b80f561c762f/docs/ghostnet-preview/kit/START.md#L1-L7
[scope]: https://github.com/Alex-Pennington/mARScom/blob/ad42223d46cc986390e60266c622b80f561c762f/docs/ghostnet-preview/kit/SOURCES.md#L12-L18
[addr]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/ADDRESSES.md#L32-L34
[cards]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/CONTRACT.md#L24-L29
[report]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/REPORT.md#L3-L9
[pr1]: https://github.com/Alex-Pennington/mARScom/blob/25b13a6ac1ef6befb945431414f622e91097f619/docs/pr1/07-evidence.md#L56-L57
[pins]: https://github.com/Alex-Pennington/mARScom/blob/495d6b6b2aac39693c8adc2c61086a4046cfc9fc/station-pins.txt#L1-L9
[map]: https://github.com/Alex-Pennington/mARScom/blob/495d6b6b2aac39693c8adc2c61086a4046cfc9fc/station-files.txt#L120-L121
[review]: https://github.com/Alex-Pennington/mARScom/blob/415b554781d83d2ce5536660b4e6cedbf200cc88/docs/ghostnet-preview/DATA-AND-NETWORK.md#L1-L11
[fetch]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L79-L92
[loop]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L925-L930
[webbuild]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L966-L973
[time]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L1604-L1626
[gpl]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/LICENSE#L195-L270
[station]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/README.md#L1-L5
[stationL]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/LICENSE#L1-L4
[web]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/README.md#L1-L5
[webL]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/LICENSE#L1-L4
[network]: https://github.com/Alex-Pennington/mARScom-network/blob/6750ad01f3143975b80cafd2053b0ec9abc3bb72/README.md#L1-L5
[networkL]: https://github.com/Alex-Pennington/mARScom-network/blob/6750ad01f3143975b80cafd2053b0ec9abc3bb72/LICENSE#L1-L4
[apps]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/README.md#L1-L5
[appsL]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/LICENSE#L1-L4
[link]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/README.md#L1-L5
[linkL]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/LICENSE#L1-L4
[modem]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/README.md#L1-L5
[modemL]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/LICENSE#L1-L4
[audit]: https://github.com/Alex-Pennington/mARScom-audit/blob/a811e823dbfd97280f4f0e104e447ecaf9e2aa6a/README.md#L1-L5
[auditL]: https://github.com/Alex-Pennington/mARScom-audit/blob/a811e823dbfd97280f4f0e104e447ecaf9e2aa6a/harness/LICENSE#L1-L4
[contracts]: https://github.com/Alex-Pennington/mARScom-contracts/blob/839d7be813326afcd843313451bbc2e283789def/README.md#L1-L5
[contractsL]: https://github.com/Alex-Pennington/mARScom-contracts/blob/839d7be813326afcd843313451bbc2e283789def/v1/LICENSE#L1-L4
[harness]: https://github.com/Alex-Pennington/mARScom-harness/blob/1f54b55a937c9547e30b9d3df825afe28e219af6/README.md#L1-L5
[harnessL]: https://github.com/Alex-Pennington/mARScom-harness/blob/1f54b55a937c9547e30b9d3df825afe28e219af6/LICENSE#L1-L4
[spdx]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/src/ale_link.cpp#L1-L3
[ale]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/third_party/openALE/README.md#L1-L13
[mit]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/third_party/openALE/LICENSE#L1-L14
[ibm]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/src/assets/fonts/OFL.txt#L1-L9
[ofl]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/src/assets/fonts/OFL.txt#L47-L77
[npm]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/package-lock.json#L1-L30
[react]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/package-lock.json#L2668-L2688
[cisa]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/docs/references/cisa/README.md#L1-L13
[appc]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110b-appc/README.md#L1-L8
[turbo]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110b-appc/tools/turbo_bench.py#L1-L4
[card]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/guide/START.page#L1-L6
[mirror]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/src/core/core-guide/START.page#L1-L6
[phoenix]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110-modem/README.md#L1-L7
[ml]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110-modem/LICENSE#L1-L4
[codec]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110-modem/extern/codec2/src/codec2.c#L3-L22
[lgpl]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110-modem/extern/codec2/COPYING#L271-L328
[kiss]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110-modem/extern/codec2/src/kiss_fft.c#L1-L25
[ldpc]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110-modem/extern/codec2/src/mpdecode_core.c#L670-L684
[series]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/videos/README.md#L1-L17
[frames]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/videos/README.md#L19-L32
[meet]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/videos/meet/README.md#L3-L10
[walk]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/videos/first-five/README.md#L3-L13
[alpha]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/videos/alpha/README.md#L3-L12
[invite]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/videos/alpha/english.srt#L13-L16
[t02]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/T02/README.md#L15-L21
[barlow]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/T02/source/type/barlow.txt#L1-L5
[mono]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/T02/source/type/mono.txt#L1-L5
[sans]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/prototypes/T02/source/type/ibm-plex-sans.txt#L1-L5
[catalog]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/907e1bd3bbdf401c85bd815d9fa32b2b6e1bef0c/catalog.js#L1-L11
[deck]: https://github.com/Alex-Pennington/mARScom-tutorials/blob/545585b047f6e6503b54d4abec06856c0c5ef4e7/tutorial/cards/README.md#L1-L18
[origin]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/README.md#L20-L22
[imports]: https://github.com/Alex-Pennington/mARScom-modem/blob/72a898d52a8a1a57498c37c11ad4fbe145e53480/third_party/m110-modem/IMPORTED.md#L5-L16
[apps67]: https://github.com/Alex-Pennington/mARScom-apps/pull/67
