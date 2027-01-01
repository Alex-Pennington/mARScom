# What stays on the computer and what goes out?

**Candidate 12 · No-radio trial · Internal draft for [#161][issue] · Distribution on hold**

## Proposed introduction for [#164][page]

Installation needs the internet to download software. Use a spare computer and a local account with permission to install programs. The station keeps [setup details and contacts][edits], [logs][runlog] and [practice files][training] on disk. Use only made-up details, even in a draft. Closing the page leaves the station running. [Setup][contract] · [Local files][install] · [Service][service]

The browser [checks practice text][compose] with a program on this computer. The expected result is **“not sent”**. Other programs, including the browser and clock service, can still contact the internet. We have no candidate 12 measurement of all outgoing connections. [Practice][practice] · [Earlier network check][offline]

Keep the two report forms private. No automatic submission was found in the reviewed steps. Save only the sanitized results separately, then restore the spare computer. The private reporting route is undecided. [Reporting][report] · [Recovery][install]

## Scope and versions

Use the [#132 contract][contract] for a clean, spare x86-64 Mint 22.3 desktop, Local browser, ARS, encryption off, No transmitter and all radio hardware disconnected. Keep real radio silence on. Stop on a send question, a live queue change or an unexpected delivery indication. See [the practice card][practice] and [#138][i138].

| Input | Exact revision |
| --- | --- |
| [Kit definition][kit] | `ghostnet-preview-c12-draft-1` from `ad42223d46cc986390e60266c622b80f561c762f` |
| [Supplement][contract] and [PR1 guide][guide] | `2ff2e09af54ffe2da2c2dcb4c7330223aa314f09` and `25b13a6ac1ef6befb945431414f622e91097f619` |
| [Installer][installer] and [index][pins] | `9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920` and `495d6b6b2aac39693c8adc2c61086a4046cfc9fc` |
| [Web screen][connect] and [message core][core] | `ea68ebd6abc346cdaca9f2ee0f917460a0282edc` and `2f736c919c316416ea444131758dded96be08850` |

The [builder][builder] reads three separate revisions. The kit ID identifies the proposed instructions. The [C12 installation record][clean] names the matching installer and index. Use of this exact packaged kit is **unknown**. No new station run was made for this review.

## Evidence for [#140][decision]

**Review** means the pinned C12 files below. **Observed** means a recorded virtual-machine result, with the candidate named. **Unknown** means there is no matching observation here. The local account above applies throughout. The [guide][guide] and [report instructions][report] specify no separate mARScom, code-host or reporting login. The test card supplies the fictional identity.

### Local data and retention

Treat the files below as private until the [recovery step][install]. Unless stated otherwise, automatic expiry is **unknown**. A closed window, a restart or an edit is insufficient evidence of deletion.

| Step | Review of C12 | Observed result or limit |
| --- | --- | --- |
| Download and install | Keep the installer checkout. `~/.local/share/marscom-install/` holds source, build and web files. `~/.local/state/marscom-install/` holds dated run logs, stage output and an installed record of revisions, file hashes and services. The installer masks the home path and some IP addresses. Keep the log private. [Paths][paths] · [log filter][mask] · [run log][runlog] · [record][record] · [guide][guide] | [C12 clean install][clean] passed in 22 minutes with scripted console input. Package caches, shell history, system journals and their retention on a particular desktop are **unknown**. |
| Enter and edit values | Setup saves answers even before final installation in `~/.config/marscom-station-files/`, including the call, address book and node entries. It applies values to the core and tables under `/etc/greybeard-ale` and `~/greybeard-ale/local`. It tracks applied values separately. [Saved answers][setup] · [files][edits] · [tables][tables] · [local paths][paths] · [state][state] · [core values][values] | [C12 update and repair cases][clean] retained fictional data, including a waiting message. The [clean run][install] ended after the first restart checks. The guide edit and second restart on that clean build remain **unknown**. |
| First start and restart | The core uses `~/.config/phoenix-nest-mars/appliance.conf` and normally `~/.local/share/phoenix-nest-mars/`. A station database can hold message bodies, endpoints, times, status and events. First use can create a private `.id` file beside it. Keep the whole directory private. [Paths][paths] · [station call][dbdir] · [database][db] · [schema][schema] · [identity][keys] | The installer enables the [user service][service] separately from the browser. [C12][clean] restarted with radio silence on. Exact local database contents after this trial are **unknown**. |
| Diagnostics and recordings | `startup-check.txt` in installer state records the last boot check and time. `~/.local/share/greybeard-ale/health/` holds current health, changes in `health.log` and raw checks, including clock and disk checks. The installer prepares a captures folder and records storage at `/srv/greybeard-store`, normally backed by `/var/lib/greybeard-store`. [Startup file][startupfile] · [boot check][startup] · [health path][healthpath] · [records path][recordpath] · [checks][health] · [captures][service] · [mount][mount] | [No-radio setup][noradio] expects no sound device held by the controller. Whether any audio files were created is **unknown**. A folder or low-space notice alone cannot show whether anything was captured. Separate records media need separate accounting. |
| Type and cancel | Leaving a field can pass the recipient, subject and text to the local core for validation. Confirming the drop closes the form. The UI does not keep that draft for the next compose screen. Browser recovery copies, caches and traces of typed text elsewhere are **unknown**. [Fields][compose] · [drop][drop] · [local check][check] | [C10 P4–P6][offline] showed a refusal and closed the form. Whether a C12 desktop retains recoverable text after cancellation is **unknown**. |
| Leave practice or restart | The separate `.training` directory beside the station database holds simulated stations, addresses, identities, databases and sample traffic. Leaving stops the simulation. Re-entry can reuse those files. Reset attempts to remove and recreate the directory and is outside this card. [Directory][dir] · [routing][routing] · [practice data][training] · [stop and reset][stop] | [C10 P7–P10][offline] returned to the real store with no practice item in the live queue. Startup events accumulated. No keying request was seen on the no-transmitter build. Simulated acknowledgements do not establish delivery. C12 repeat **unknown**. |
| Prepare feedback | Use the [#135 instructions][report], [PR1 form][form] and [extra rows][rows]. Keep one pair per attempt off the test disk or on paper. Example — `TRIAL-07 · D3 BLOCKED · connection state unknown · D4 NOT RUN`. Include build IDs, machine class, timings, help and short sanitized differences. Omit identifying details, passwords, keys, logs, recordings and screenshots. | Return requires a deliberate private action. Hold both copies. Recipient, route, retention period and deletion of shared copies are **unknown** pending [#140][decision]. |
| Recover the computer | The installer’s [fresh rebuild][fresh] keeps packages, settings, tables and recordings and backs up the database. [Recovery R1][install] calls for restoring the prepared image or clean system and checking startup. Desktop undo alone leaves ModemManager masked. | [C10 R1][restore] simulated restoration with a new virtual disk. Physical restoration and erasure of residual data are **unknown**. Account separately for off-device reports, backups, external media and any provider records. Restoring the test disk cannot remove those copies. |

### Connections and information sent

| When and purpose | Destination and information | Evidence and limits |
| --- | --- | --- |
| Required during installation | GitHub receives requests for the installer, index and component sources at the selected revisions. System mirrors receive package index and package requests. The npm package sources receive dependency requests for the web build. | [Guide][guide] · [kit sources][sources] · [version check][version] · [Git fetch][git] · [apt][apt] · [npm][npm]. This npm command disables audit and funding prompts. Exact endpoints, headers, resolver traffic, package scripts and provider retention are **unknown**. |
| Local station use | The page and its WebSocket use loopback on `127.0.0.1:4101`. The browser requests screen files and exchanges commands, status and form values with the local core. The practice pair communicates in software. | [Page][guide] · [connection][connect] · [socket][ws] · [fields][compose] · [practice pair][training]. The [web build][build] checks [embedded URLs][scan]. Static checking cannot establish complete runtime behavior. |
| Background activity while connected | The installer enables chrony. Its default pools can receive clock queries. The desktop can check connectivity. The browser can make its own service and start-page requests. Optional external links would request a page at its host. Browser sync, extensions, OS updates and optional radio hardware are outside the trial evidence. | [Time setup][clock] · [link handling][sources] · [C10 observation][offline]. After sign-in, seven minutes without a browser showed time servers and a desktop check. Opening the browser added vendor and start-page traffic. Separate runs gave no per-process attribution. Exact payloads and C12 behavior are **unknown**. |
| Updates, analytics and reports | The [clean trial][install] excludes upgrades. A deliberate [installer update][update] can fetch sources and dependencies again. The [report pair][report] is completed by hand. No station telemetry destination, automatic report upload or automatic station update was identified in the cited install, screen and reporting paths. | **Unknown** across all processes and dependencies. Neither a disconnected run nor a blocked connection establishes what a connected machine attempts. Do not promise zero external traffic. |

### What still needs an approved observation

- [#137][i137] — Match the exact kit and both commits. Check the edit, second restart, diagnostic and recording inventory, and R1 recovery. Record categories and outcomes only. Do not attach raw files.
- [#138][i138] — The [C10 virtual link test][offline] recorded working help, practice, editor and restart with the link disabled. The separate blocked run could not identify attempted destinations. That C10 record does not give a separate network reading after sign-in for D3. C12 status after sign-in is **unknown**. Record the disconnect method and check again **after sign-in**. Under [D3–D4][practice], reconnection means D3 FAIL, unverifiable status means D3 BLOCKED, and either leaves D4 NOT RUN. Verify local refusal, cancellation, exit, live queue, keying and connected traffic separately.
- [#140][decision] — Hold any broader claim until matching observations and the private feedback decision are recorded. Recheck the pins and all evidence if the candidate changes. These are gaps in the review, with no request to run a station or distribute materials.

[issue]: https://github.com/Alex-Pennington/mARScom/issues/161
[page]: https://github.com/Alex-Pennington/mARScom/issues/164
[edits]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/guided_setup.py#L659-L824
[runlog]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L2308-L2310
[training]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/training.cpp#L144-L216
[contract]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/CONTRACT.md
[install]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/INSTALL.md
[service]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L990-L1026
[compose]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/src/screens/Compose.tsx#L480-L508
[practice]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/PRACTICE.md
[offline]: https://github.com/Alex-Pennington/mARScom/issues/138#issuecomment-8260259181
[report]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/REPORT.md
[i138]: https://github.com/Alex-Pennington/mARScom/issues/138
[kit]: https://github.com/Alex-Pennington/mARScom/blob/ad42223d46cc986390e60266c622b80f561c762f/docs/ghostnet-preview/kit/kit.json
[guide]: https://github.com/Alex-Pennington/mARScom/blob/25b13a6ac1ef6befb945431414f622e91097f619/docs/pr1/05-guide.md
[installer]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh
[pins]: https://github.com/Alex-Pennington/mARScom/blob/495d6b6b2aac39693c8adc2c61086a4046cfc9fc/station-pins.txt
[connect]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/src/core/connect.ts
[core]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/main.cpp
[builder]: https://github.com/Alex-Pennington/mARScom/blob/ad42223d46cc986390e60266c622b80f561c762f/tools/ghostnet_kit.py#L178-L195
[clean]: https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8272505860
[decision]: https://github.com/Alex-Pennington/mARScom/issues/140
[paths]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L67-L86
[mask]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L192-L198
[record]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L1759-L1785
[setup]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/guided_setup.py#L1-L48
[tables]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/station_values.py#L1093-L1128
[state]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/station_values.py#L986-L1007
[values]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/station_values.py#L1196-L1243
[dbdir]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/station_values.py#L220-L224
[db]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/main.cpp#L992-L1006
[schema]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/store.cpp#L141-L154
[keys]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/main.cpp#L341-L370
[startupfile]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/station_setup.py#L21-L24
[startup]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/station_setup.py#L159-L171
[healthpath]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L1528-L1533
[recordpath]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L1414-L1418
[health]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/tools/station_health.py#L1-L108
[mount]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L1460-L1479
[noradio]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L2004-L2007
[drop]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/src/screens/Compose.tsx#L700-L717
[check]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/api_server.cpp#L621-L649
[dir]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/api_server.cpp#L2925-L2929
[routing]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/api_server.cpp#L3102-L3161
[stop]: https://github.com/Alex-Pennington/mARScom-apps/blob/2f736c919c316416ea444131758dded96be08850/appliance/src/training.cpp#L311-L329
[form]: https://github.com/Alex-Pennington/mARScom/blob/25b13a6ac1ef6befb945431414f622e91097f619/docs/pr1/06-report.txt
[rows]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/REPORT-ROWS.txt
[fresh]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install_fresh.sh#L125-L132
[restore]: https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8260258883
[sources]: https://github.com/Alex-Pennington/mARScom/blob/ad42223d46cc986390e60266c622b80f561c762f/docs/ghostnet-preview/kit/SOURCES.md
[version]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L537-L566
[git]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L891-L931
[apt]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L382-L413
[npm]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L336-L350
[ws]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/src/core/client.ts#L10-L12
[build]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/package.json#L8-L10
[scan]: https://github.com/Alex-Pennington/mARScom-web/blob/ea68ebd6abc346cdaca9f2ee0f917460a0282edc/scripts/check-offline.mjs#L1-L21
[clock]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install.sh#L1604-L1626
[update]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/scripts/install_fresh.sh#L223-L267
[i137]: https://github.com/Alex-Pennington/mARScom/issues/137
