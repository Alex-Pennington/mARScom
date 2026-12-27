# From USB to a confirmed first transmission

[Live tracker and task status](https://github.com/Alex-Pennington/mARScom/issues/59) · [Start with issue 60](https://github.com/Alex-Pennington/mARScom/issues/60)

## Project setup

The tracker groups the work into four milestones. To create missing native GitHub milestones and assign the eleven tasks, use an authenticated GitHub CLI with issue write access from this branch. This is a one-time project administration task. It is independent of the station build and tests.

```sh
python3 tools/usb_milestones.py
python3 tools/usb_milestones.py --apply
```

The first command checks the plan without writing. The second reuses matching open milestones and checks each assignment after writing. It stops on an existing conflicting assignment or closed milestone. Rerun after an interruption. Keep the parent tracker outside individual milestones.

## Outcome

A member with a supported clean computer and verified USB media can reach a confirmed first test message in ten guided steps, offline and without a shell. Installation never keys the radio. A human authorizes the bench send. Count success only when the intended peer receives the exact fresh message and the operator can see the result.

Follow [ROADMAP.md](https://github.com/Alex-Pennington/mARScom/blob/main/ROADMAP.md) and coordination [#20](https://github.com/Alex-Pennington/mARScom/issues/20). This plan prepares stages 8 and 9. Alex retains the readiness decision before stage 8. No release or live station changes are authorized by this backlog.

## Coding agent — start here

Take [#60](https://github.com/Alex-Pennington/mARScom/issues/60) first. Read the current suite pins and inspect the repositories named in each issue before editing. Check [#20](https://github.com/Alex-Pennington/mARScom/issues/20) for active work and record your scope there before overlapping another change. Your first deliverable is a baseline matrix and an offline gap report against the existing installer. Submit one focused PR per change in its owning repository, link it here and record the command, expected result, actual result and untested cases. Keep main green. No force pushes. Alex decides merges.

After [#60](https://github.com/Alex-Pennington/mARScom/issues/60), work on [#61](https://github.com/Alex-Pennington/mARScom/issues/61) and readiness prerequisites. When stage 8 opens, the media work and setup tool integration can progress independently. Join them at [#66](https://github.com/Alex-Pennington/mARScom/issues/66). Require [#64](https://github.com/Alex-Pennington/mARScom/issues/64), [#66](https://github.com/Alex-Pennington/mARScom/issues/66) and [#67](https://github.com/Alex-Pennington/mARScom/issues/67) before the end-to-end rehearsal. Reserve real equipment with the bench lead only after the rehearsal passes. Stage 9 publication follows evidence and review. An unavailable bench means pending hardware evidence.

## Ten operator steps proposed for validation

| Step | What the member does | Observable outcome |
|---|---|---|
| 1 | Boot the verified USB on a supported computer | Offline setup opens and integrity checks pass |
| 2 | Check the hardware and choose the destination | Source and protected disks are excluded |
| 3 | Confirm installation, then restart as prompted | The installed station boots independently with transmission inhibited |
| 4 | Enter the station identity and select the intended service | Local identity and service validate |
| 5 | Confirm radio, control port and audio devices | The screen shows supported capabilities or receive-only status |
| 6 | Review the permitted channel plan, schedule and clock | The controller and screen agree on a valid selection |
| 7 | Complete the training exercise and receive checks | Practice stays isolated and the operator can identify the peer |
| 8 | Review station readiness and the approved bench setup | All existing interlocks are satisfied or a specific refusal is shown |
| 9 | Select the test peer and review a fresh test message | Recipient and message are visible for review |
| 10 | Explicitly confirm one send and check the peer result | Exact receipt is confirmed or the failure remains visible |

This is a new operator workflow to validate. Installer stages 0–10 remain internal. The seven START items are service-dependent. The separate roadmap measurement of fewer than ten key presses starts at the agreed ready screen. Record both the complete setup effort and the send measurement. Do not remove confirmations to meet a count.

## Milestones and dependencies

### USB 1 · Baseline and operator contract

- [#60](https://github.com/Alex-Pennington/mARScom/issues/60) — Map the current installer, member stick and outstanding readiness work
- [#61](https://github.com/Alex-Pennington/mARScom/issues/61) — Specify ten operator steps and the evidence for each transition (after [#60](https://github.com/Alex-Pennington/mARScom/issues/60))

### USB 2 · Offline media and recovery

- [#62](https://github.com/Alex-Pennington/mARScom/issues/62) — Build a pinned offline payload for the existing station installer (after [#60](https://github.com/Alex-Pennington/mARScom/issues/60))
- [#63](https://github.com/Alex-Pennington/mARScom/issues/63) — Boot verified USB media and protect the installation target (after [#62](https://github.com/Alex-Pennington/mARScom/issues/62))
- [#64](https://github.com/Alex-Pennington/mARScom/issues/64) — Make interrupted installs, upgrades and rollback recoverable (after [#63](https://github.com/Alex-Pennington/mARScom/issues/63))

### USB 3 · Guided station setup

- [#65](https://github.com/Alex-Pennington/mARScom/issues/65) — Use one setup tool and validator for member station files (after [#61](https://github.com/Alex-Pennington/mARScom/issues/61))
- [#66](https://github.com/Alex-Pennington/mARScom/issues/66) — Implement the resumable ten-step screen and training route (after [#61](https://github.com/Alex-Pennington/mARScom/issues/61), [#63](https://github.com/Alex-Pennington/mARScom/issues/63), [#65](https://github.com/Alex-Pennington/mARScom/issues/65))
- [#67](https://github.com/Alex-Pennington/mARScom/issues/67) — Prove setup and recovery cannot key a radio (after [#61](https://github.com/Alex-Pennington/mARScom/issues/61), [#65](https://github.com/Alex-Pennington/mARScom/issues/65))

### USB 4 · First transmission and acceptance

- [#68](https://github.com/Alex-Pennington/mARScom/issues/68) — Rehearse the complete offline journey in a clean environment (after [#64](https://github.com/Alex-Pennington/mARScom/issues/64), [#66](https://github.com/Alex-Pennington/mARScom/issues/66), [#67](https://github.com/Alex-Pennington/mARScom/issues/67))
- [#69](https://github.com/Alex-Pennington/mARScom/issues/69) — Verify a first message on a clean tester computer with the bench lead (after [#68](https://github.com/Alex-Pennington/mARScom/issues/68))
- [#70](https://github.com/Alex-Pennington/mARScom/issues/70) — Generate the offline quickstart and prepare the readiness review (after [#68](https://github.com/Alex-Pennington/mARScom/issues/68), [#69](https://github.com/Alex-Pennington/mARScom/issues/69))

## Evidence and scope

- [#20](https://github.com/Alex-Pennington/mARScom/issues/20) records successful station builds and dummy-load traffic. The missing proof is an independent operator starting with a clean computer and USB media. The [installation record](https://github.com/Alex-Pennington/mARScom-station/blob/main/docs/install-from-scratch.md) and [installer](https://github.com/Alex-Pennington/mARScom-station/blob/main/scripts/install.sh) are the baseline.
- Reuse the [START guide](https://github.com/Alex-Pennington/mARScom-apps/blob/main/guide/START.page). Keep the member installation USB separate from a service handout. Ground zero here means a clean computer. The deferred Level 0 work in Alex-Pennington/mARScom-audit#6 stays separate.
- Track Alex-Pennington/mARScom-station#5 alongside [#69](https://github.com/Alex-Pennington/mARScom/issues/69). Use the current suite and existing tutorial framework. Keep all build, simulation and recovery checks runnable locally without hosted CI.
- For each claim link the exact version, sanitized result and required follow-up. No frequencies, recordings, credentials or private side-loads in GitHub. A simulation cannot close a hardware check. Close this tracker only after the review in [#70](https://github.com/Alex-Pennington/mARScom/issues/70) and disposition of all outstanding failures.

## First review packet

| Record | Minimum evidence |
|---|---|
| Baseline | Suite pin, OS and architecture, installer stage, current source file, input, network dependency, gap, owner |
| Journey | Step ID, operator action, observed signal, refusal reason, retry or resume point, test identifier |
| Result | Run ID, device class, build and image digest, test type, expected and observed outcome, evidence link |
| Handoff | PRs by repository, commands, regression comparison, remaining risks, next unblocked issue |

For a failed run retain a redacted diagnostic and the last successful step. Do not silently skip a step or replace a missing result with an earlier run. Recheck dependent steps after fixes. Keep the live issues authoritative for status.
