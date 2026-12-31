# GhostNet technical preview of mARScom C10-PR1

**Engineering handoff · 30 December 2026, corrected 31 December · Internal review · Distribution on hold**

[Live plan](https://github.com/Alex-Pennington/mARScom/issues/125) · [First task](https://github.com/Alex-Pennington/mARScom/issues/130) · [PR1 lifecycle](https://github.com/Alex-Pennington/mARScom/blob/pr1/PR1.md) · [Roadmap](https://github.com/Alex-Pennington/mARScom/blob/main/ROADMAP.md)

## Assignment for the coding agent

Start with #130 and #132. Check the release files and inventory the PR1 draft. Post a short table of current evidence, gaps and owners in the trackers before changing anything. Work from approved revisions in the owning repository. Coordinate with the existing PR1 editor through [#20](https://github.com/Alex-Pennington/mARScom/issues/20). Keep the release branch, main, station configuration and bench untouched during this review. Work on one reviewable change per PR. Link the issue, local test commands, observed results and unresolved gaps. The project owner selects staff and decides merges.

The version comparison and the supplement are done as drafts: [contract](CONTRACT.md), [installation and recovery](INSTALL.md), [address data](ADDRESSES.md), [practice card](PRACTICE.md) and [extra report rows](REPORT-ROWS.txt). Nobody walked them yet (#137, #138). Do not fill missing tester evidence with a result from an earlier build.

## What the preview should establish

Can an independent technical evaluator use a spare Linux computer to set up an ARS station, recover from an ordinary entry error, restart, change one value, practice locally and report exactly what worked without sharing station details? Assess connected installation and disconnected use separately.

Use stock PR1. Keep one tested set of components and one set of installation instructions. The supplement should help GhostNet evaluators interpret the results. It should contain no new modem, permanent fork, real station roster, automatic tuning, external accounts or control service. No upstream publication, distribution or radio operation is part of this handoff.

## Baseline checked on 30 December

| Reference | Station assembly | Core assembly | Evidence |
|---|---|---|---|
| [C10 PR head](https://github.com/Alex-Pennington/mARScom/tree/0b5a6348b8a222d79f0293900a6a9faf6b9d523f) | `3237e02a` | `03354875` | [#124](https://github.com/Alex-Pennington/mARScom/pull/124) reports two equal assemblies, T0, T1 and a Mint VM test with a simulated radio. The three release files match the main merge. |
| [C10 merge](https://github.com/Alex-Pennington/mARScom/tree/707c1f3e380c0bee7644570ba0eeef6ce66990b3) | `3237e02a` | `03354875` | Reference for the local comparison. The first C10 trial in [#111](https://github.com/Alex-Pennington/mARScom/issues/111) used an earlier build. |
| [PR1 now](https://github.com/Alex-Pennington/mARScom/tree/b526fc0ad4e465770460d1c78636830fcc2359c3) | `3237e02a` | `03354875` | Candidate 10 since 30 December. The three release files are identical to the tested commit ([#130](https://github.com/Alex-Pennington/mARScom/issues/130#issuecomment-8249600463)). The [PR1 papers](https://github.com/Alex-Pennington/mARScom/tree/b526fc0ad4e465770460d1c78636830fcc2359c3/docs/pr1) were written new for candidate 10 |

The table was corrected on 31 December. The first review compared PR1 when it held candidate 9; that result is in the history of this file and in #130. The recorded results of candidate 10, with the run-record state, are in [#131](https://github.com/Alex-Pennington/mARScom/issues/131#issuecomment-8249847389). A report on candidate 9 cannot fill a row of candidate 10.

### Recheck locally

From a checkout of this handoff branch, run the commands below with a second, clean checkout of the proposed PR1 commit. The script reads three files and makes no requests.

```sh
git -C ../marscom-pr1 rev-parse HEAD
git -C ../marscom-pr1 status --short
python3 tools/ghostnet_baseline.py ../marscom-pr1
```

Record the full commit and confirm the checkout is clean and comes from the designated PR1 history. A zero exit means exact content equality with the original C10 set. A nonzero exit means hold and investigate. Compare the receipt, component pins and file list independently if a later maintenance revision is approved. A new build needs its own evidence under PR1.md. Do not change expected hashes merely to get a pass. Matching files alone cannot prove provenance, successful qualification or permission to distribute.

## Milestones and work order

### [GN1 · Qualify the C10-PR1 baseline](https://github.com/Alex-Pennington/mARScom/issues/126)

Match the approved C10 suite to an immutable PR1 revision, trace the exact validation history and resolve any installation blockers. PR1 selects candidate 10 since 30 December.

- [#130](https://github.com/Alex-Pennington/mARScom/issues/130) — Identify the C10 build intended for PR1 and compare all release files (can start now)
- [#131](https://github.com/Alex-Pennington/mARScom/issues/131) — Verify station qualification and decide which results support preview claims (after [#130](https://github.com/Alex-Pennington/mARScom/issues/130))
- [#132](https://github.com/Alex-Pennington/mARScom/issues/132) — Define the evaluator contract and coordinate with the existing PR1 guide (can start now)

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

## Evaluator kit and trial design

| Kit component | Required content | How to verify |
|---|---|---|
| Start page | Build ID, scope, spare computer, backup, administrative changes, no attached radio, expected time based on actual trials | A new reader identifies the stop rule and restoration plan before starting |
| Installation guide | Exact station checkout and index revision, dependency source, local browser, No transmitter, test data | A clean installation selects the intended revision without relying on a floating default |
| GhostNet supplement | Address versus channel distinction, synthetic examples, evidence for each capability and exclusions | Compare with the upstream header and pinned schemas. No operational information in examples |
| Practice card | One reversible change, two restarts, standalone checks, local practice and exit | Observer records actual screen state and any prompts or assistance |
| Evidence and recovery | Readable local report, support matrix, known defects, restoration steps, private return route | A reader can finish the report disconnected and restore the test machine |
| Manifest | Kit ID, source revisions, file hashes and sizes, licences, change log and superseded versions | Rebuild, compare and check internal links without external networking |

Start with Linux Mint 22.3 x86-64 in local-browser mode. The [C10 operator guide](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/docs/operator-setup.md) requires downloads or mirrors. The [installer](https://github.com/Alex-Pennington/mARScom-station/blob/2886adfae386644e652febaeff495ee874e6d628/scripts/install.sh) can default to main. Its USB check concerns radio interfaces. The installer can disable ModemManager. Use a disposable target with a restoration plan. Record Ubuntu, Pi, monitor and radio combinations outside the tested configuration separately.

### Test matrix

| Case | Fixture and action | Required observation |
|---|---|---|
| A | Clean VM with empty caches, first install and repeat from clean state | Exact version and successful checks on both runs. Record dependency sources and duration |
| B | Invalid input, missing dependency, interrupted install, mismatched version | Explicit failure or correction. No false success. Stop that run and start a separate recovery case |
| C | No transmitter, restart, edit, restart | Chosen values persist. EMCON state and absent transmit path agree with the setup |
| D | Remove external network access after setup, keep loopback | Record local UI, help, edit, practice and restart separately. Record every outside dependency |
| E | Compose, check and exit practice, including cancel and restart | No live queue change, unintended keying request or false delivery result |
| F | Internal evaluator on a spare physical computer | Same steps from the packaged guide, recorded help, actual times, private report and successful restoration |
| G | Limited opt-in pilot after approval | Report outcomes by immutable kit ID, pause on red flags and secure a separate exit decision |

The [practice decision](https://github.com/Alex-Pennington/mARScom-web/issues/56) allows local message checks only. The [upstream HFN file](https://github.com/s2underground/GhostNet/blob/main/hfn-ale-net.csv) contains slot numbers and addresses. Neither the practice exercise nor the address data establishes a live GhostNet link. Record unsupported or untested behavior plainly. Keep the full [USB and ten-step effort](https://github.com/Alex-Pennington/mARScom/issues/59) and real bench qualification in their existing workstreams.

## Review and reporting

Use the PR1 report form with the [extra rows](REPORT-ROWS.txt). There is no second form. Summarize results by kit revision, including all incomplete trials. Count an assisted completion separately. Record unaided completions divided by starts, failure count by first failed step, install time and offline limitations. Give raw counts for small samples. Do not infer hardware support from a VM or combine results from different release pins.

- **Stop the exercise** on a failed stage, lock warning or a mismatch. Mark the first failure FAIL and remaining steps NOT RUN. Mark an unmet prerequisite BLOCKED. Keep only the minimum sanitized evidence.
- **Hold distribution** on an unexpected transmission request, mixed versions, sensitive data exposure or unintended system change. Preserve local evidence privately. Escalate to the project owner. Reproduce on disposable fixtures, correct through the owning repo, and retest affected cases before reconsideration.
- **Proceed to review** when the released pins and evidence match, the kit is reproducible, one unaided internal physical trial passes, limitations are accurate and a private reporting route is confirmed. These are proposed preview criteria. Alex decides whether and to whom to distribute. No public release or GhostNet endorsement follows automatically.

## GitHub milestone administration

The four linked milestone issues are usable immediately. If native milestones are missing, an authenticated project maintainer or coding agent with issue write authority can run the following commands from the handoff checkout.

```sh
python3 tools/ghostnet_milestones.py
python3 tools/ghostnet_milestones.py --apply
```

The first command only reads GitHub. The second creates missing milestones from [milestones.json](milestones.json) and verifies the 12 task assignments. It skips matching assignments and stops before writes on unexpected titles, conflicting assignments or changed milestone definitions. Rerun after partial interruption. Keep the umbrella and four tracking issues outside the native milestones so progress counts only the work items. This one-time administration step is independent of installation and local tests.
