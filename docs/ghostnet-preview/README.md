# GhostNet technical preview · C12-PR1

**Internal review · 1 January 2027 UTC · Clean installation only · Distribution on hold**

[Tracker](https://github.com/Alex-Pennington/mARScom/issues/125) · [Current PR1 status](https://github.com/Alex-Pennington/mARScom/blob/pr1/PR1.md) · [Evidence](https://github.com/Alex-Pennington/mARScom/issues/131) · [Kit draft](https://github.com/Alex-Pennington/mARScom/pull/152)

A new operator should be able to set up a spare Linux Mint 22.3 computer with no radio, compare the saved and active settings across two restarts, check a practice message and report disconnected behavior. Read [the contract](CONTRACT.md), [installation checks](INSTALL.md), [address note](ADDRESSES.md), [practice card](PRACTICE.md) and [report instructions](REPORT.md).

## Version control

[PR1 25b13a6a](https://github.com/Alex-Pennington/mARScom/tree/25b13a6ac1ef6befb945431414f622e91097f619) matches the version list, file list, assembly receipt and assembly script of the [tested C12 index](https://github.com/Alex-Pennington/mARScom/tree/495d6b6b2aac39693c8adc2c61086a4046cfc9fc). The installer is [9dcfd5e7](https://github.com/Alex-Pennington/mARScom-station/tree/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920). The station and core assemblies are `8d4f53b2` and `be53bfae`. The historical C10 checker on the handoff branch targets the earlier release. Do not use its verdict for C12.

PR1 links in these source papers follow the review branch for convenience. The kit builder resolves them against the single PR1 revision in its kit.json. Use the built manifest to identify the exact text tested. Repeat the comparison when the revision changes. Reject a changed software pin until the integration lead supplies matching qualification evidence.

## What has actually been checked

| Build | Evidence | Boundary |
| --- | --- | --- |
| C12 | [Project record](https://github.com/Alex-Pennington/mARScom/blob/25b13a6ac1ef6befb945431414f622e91097f619/ROADMAP.md#step-2-complete-the-open-conditions) reports T0, T1, both setups, 27 of 27 T6 steps and exact first message after restart | Development stations on dummy loads only |
| C12 clean install | [#137](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8272505860) records an automated run on virtual Mint 22.3 without a radio through the first restart and step 5 | No credit for step 6, disconnected practice or a human walk |
| C11 | [#154](https://github.com/Alex-Pennington/mARScom/pull/154) and [#156](https://github.com/Alex-Pennington/mARScom/pull/156) report matching assemblies, T0 with one skip, T1, both station setups, all 27 T6 steps and exact first message after restart | Development bench and separate earlier integration tests. No credit for an unaided evaluator |
| C11 clean install | [#137, case D](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8262504423) passed on Linux Mint 22.3 with the final installer and index, without a radio. Both commits matched, radio silence was on after restart and both checks passed | A program drove a virtual computer. This run did not cover the full preview |
| C10 | [#137](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8260258883) recorded two automated clean installs and one silent version mismatch. [#138](https://github.com/Alex-Pennington/mARScom/issues/138) recorded practice and disconnected checks | A program drove a virtual computer. Keep those observations separate from later builds |
| Current preview | C12 document review and version checks | No person has walked the complete guide, physical disconnect, report and recovery sequence |

C12 queues all messages in a single request together or queues none. The desktop setup window stays open for the result. The station window needs at least 1280 pixels of width. The 37 guide cards still await human review. The installer checks incompatible station sources. The guide also verifies checkout and export, covers both removal menus and explains how to close the editor, health notice and startup warning. The supplement distinguishes keyboard and file duplicates, the badge and screen title, the OFF row and help text, sample counts, clock warnings, the temporary To warning and the help suggestion in D1. See the [report rows](REPORT-ROWS.txt).

## Milestones and work order

### [GN1 · Qualify the C12-PR1 baseline](https://github.com/Alex-Pennington/mARScom/issues/126)

Match the tested C12 suite to an immutable PR1 revision, trace the exact validation history and resolve any installation blockers. The file comparison is complete. The original task titles predate the C12 cut.

- [#130](https://github.com/Alex-Pennington/mARScom/issues/130) — Identify the C12 build intended for PR1 and compare all release files
- [#131](https://github.com/Alex-Pennington/mARScom/issues/131) — Verify station qualification and decide which results support preview claims (after [#130](https://github.com/Alex-Pennington/mARScom/issues/130))
- [#132](https://github.com/Alex-Pennington/mARScom/issues/132) — Define the evaluator contract and coordinate with the existing PR1 guide

### [GN2 · Prepare the no-radio evaluation kit](https://github.com/Alex-Pennington/mARScom/issues/127)

Produce a versioned, locally readable kit with a reproducible setup path, bounded GhostNet data checks, rollback instructions and a redacted report. No changes to the station distribution.

- [#133](https://github.com/Alex-Pennington/mARScom/issues/133) — Pin the guided installation and document recovery on a spare computer (after [#130](https://github.com/Alex-Pennington/mARScom/issues/130), [#132](https://github.com/Alex-Pennington/mARScom/issues/132))
- [#134](https://github.com/Alex-Pennington/mARScom/issues/134) — Check GhostNet address data and document the compatibility boundary (after [#132](https://github.com/Alex-Pennington/mARScom/issues/132))
- [#135](https://github.com/Alex-Pennington/mARScom/issues/135) — Produce a short practice exercise and a private test report (after [#132](https://github.com/Alex-Pennington/mARScom/issues/132))
- [#136](https://github.com/Alex-Pennington/mARScom/issues/136) — Assemble a versioned, locally readable preview kit (after [#131](https://github.com/Alex-Pennington/mARScom/issues/131), [#133](https://github.com/Alex-Pennington/mARScom/issues/133), [#134](https://github.com/Alex-Pennington/mARScom/issues/134), [#135](https://github.com/Alex-Pennington/mARScom/issues/135))

### [GN3 · Rehearse and verify the operator experience](https://github.com/Alex-Pennington/mARScom/issues/128)

Demonstrate the approved kit on a disposable clean target and an independently operated spare computer. Separate installation connectivity, disconnected use and practice results. Record failures as evidence.

- [#137](https://github.com/Alex-Pennington/mARScom/issues/137) — Rehearse a clean guided install, interruption and restoration (after [#136](https://github.com/Alex-Pennington/mARScom/issues/136))
- [#138](https://github.com/Alex-Pennington/mARScom/issues/138) — Measure disconnected use and confirm practice remains local (after [#136](https://github.com/Alex-Pennington/mARScom/issues/136))
- [#139](https://github.com/Alex-Pennington/mARScom/issues/139) — Run an unaided internal trial on a spare physical computer (after [#137](https://github.com/Alex-Pennington/mARScom/issues/137), [#138](https://github.com/Alex-Pennington/mARScom/issues/138))

### [GN4 · Review, pilot and decide](https://github.com/Alex-Pennington/mARScom/issues/129)

Obtain Alex’s decision on a limited external evaluation, then account for each report, regression and claim. Make a separate decision on any wider distribution.

- [#140](https://github.com/Alex-Pennington/mARScom/issues/140) — Review evidence and request a limited preview decision (after [#139](https://github.com/Alex-Pennington/mARScom/issues/139))
- [#141](https://github.com/Alex-Pennington/mARScom/issues/141) — Track the authorized pilot, triage reports and record the exit decision (after [#140](https://github.com/Alex-Pennington/mARScom/issues/140))

Use the issues for current status. The first two review tasks can begin immediately. The kit needs release evidence and all three content tasks. Both test paths must pass before the unaided trial. External evaluation needs a separate decision from Alex.


## Review decisions

No tester start until a person walks the current instructions on a physical computer, the results are reviewed and Alex authorizes the preview. Ask Skuld before requesting another rehearsal. Keep station work, upgrades and the [bootable appliance](https://github.com/Alex-Pennington/mARScom/issues/59) separate. No distribution, invitation, upstream contact or merge is authorized here.

Keep three decisions open for Alex.

- Licence for the papers
- Private route for reports
- Person responsible for answering reports

Keep only sanitized outcomes by exact build and kit ID. Record failures, skipped steps, hints and recovery separately. Pause on version drift, unsafe prompts or data exposure. Use the live issue chain to track corrections.
