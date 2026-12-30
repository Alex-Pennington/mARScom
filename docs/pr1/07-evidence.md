# PR1 | Evidence and open decisions

**Draft · Reviewers only · 30 December 2026 · Documentation review**

**Recommendation.** Retain C8 as the historical reference. Keep the alpha
draft on hold. The evidence supports a limited bench result. It cannot
establish that a new operator can install a station without help.

## What this review checked independently

I compared the C8 files with the documentation base, checked the published
commit IDs, and read the pinned installer, editor and screen text. I also
compared the draft with the public devices and Skywave Proofs pages. I did
not rebuild the pair, run a qualification test, contact a station or inspect
original test recordings, message stores or run archives.

| Version record | Value |
| --- | --- |
| [C8 fifth freeze](https://github.com/Alex-Pennington/mARScom/commit/026e613cd3fe676150ff31faa887dfe2eb8bc68d) | `026e613cd3fe676150ff31faa887dfe2eb8bc68d` |
| [Documentation base](https://github.com/Alex-Pennington/mARScom/commit/16fe76bcfae47f6c5429a308bca0c5af77e59ce1) | `16fe76bcfae47f6c5429a308bca0c5af77e59ce1` |
| [Assembled station commit](https://github.com/Alex-Pennington/mARScom/blob/026e613cd3fe676150ff31faa887dfe2eb8bc68d/station-candidate.json) | `f5ffd4613da988fcc29e1427272c1097fd7f24e9` |
| Assembled core commit | `7d6166595af13c0d7fc3e093897aedffa3f3a697` |
| [Station source pin](https://github.com/Alex-Pennington/mARScom/blob/026e613cd3fe676150ff31faa887dfe2eb8bc68d/station-pins.txt) | `a43ebe1fb40a8c108f674e2bccf48cd139edcf78` |

The [pin list](https://github.com/Alex-Pennington/mARScom/blob/026e613cd3fe676150ff31faa887dfe2eb8bc68d/station-pins.txt), [file map](https://github.com/Alex-Pennington/mARScom/blob/026e613cd3fe676150ff31faa887dfe2eb8bc68d/station-files.txt)
and [assembly receipt](https://github.com/Alex-Pennington/mARScom/blob/026e613cd3fe676150ff31faa887dfe2eb8bc68d/station-candidate.json) are byte-for-byte
identical at these two index revisions. The SHA-256 values of the pin list
and file map match the receipt. All nine child commits resolved on GitHub.
The assembled station and core are generated locally. Their IDs come from
the receipt, not from a fresh assembly. The Station source pin identifies a
different object from the assembled station commit.

## What the project reported

| Claim | Source | How to use it |
| --- | --- | --- |
| Two equal assemblies. T0 on 29 Dec at 20:56:53 UTC had 32 passes and one skip. T1 at 21:48:06 UTC had 39 passes. | [Index PR 112](https://github.com/Alex-Pennington/mARScom/pull/112) | Software and integration results for freeze five. The pull request predates T6. |
| First T6 setup stopped. Recovery produced a lock warning. The second T6 passed 27 of 27 steps on the two development stations. | [Roadmap, C8 results](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/ROADMAP.md#L32-L55) | Retain both earlier failures. The pass covered dummy loads. No on-air range claim. |
| First message after restart took 11 keys including EMCON release. The receiving station had the exact text. The later check counted 391 of 391 bytes. A different message had 810 of 1,943 bytes checked. | [Roadmap, first message and content marks](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/ROADMAP.md#L32-L44) and [key count limits](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/ROADMAP.md#L129-L136) | Exact text, key presses and checked bytes measure different things. A physical first message with silence already off remains open. |
| Verification of the C8 run records passed. | [Index PR 113 and roadmap](https://github.com/Alex-Pennington/mARScom/pull/113) | The review checked the written assertion only. A record integrity check cannot turn a failed run into a pass. |
| 19 setup and five update cases in VMs. The recovery results vary by download and update path. | [Index PR 112](https://github.com/Alex-Pennington/mARScom/pull/112) and [installation inventory, section 8](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/docs/installation-needs.md#L243-L287) | The plain download volume is from C7. Do not label it a C8 minimum. A power cut and some silent connections remain untested. |

The [public Skywave Proofs page](https://marscom.app/skywaves) read on
30 December identified the earlier `greybeard-ale 5da4efad` snapshot. Its
summary showed 169 passes and 12 failures among several categories. These
are historical counts. Place the [proposed insert](02-proofs.md) before
that summary, label the old table with its existing revision, and keep
the two denominators separate. This draft makes no change to the site.

[Web issue 50](https://github.com/Alex-Pennington/mARScom-web/issues/50)
reports a gap in browser coverage. Seven send tests need a station
controller. The issue says that T0, T1 and T6 omit this test set.
The reported passes do not establish that every screen works.

## Hardware and setup

| Check | Source and finding |
| --- | --- |
| PC eligibility | [First checks](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/scripts/install.sh#L349-L363) require x86-64, Mint 22.3 or Ubuntu 24.04, systemd, sudo and 3,145,728 KiB free at home. [Screen selection](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/scripts/install.sh#L814-L836) checks for Mint Chromium. Use those limits instead of the broader [device intake page](https://marscom.app/devices). |
| Radio evidence | [C8 model files](https://github.com/Alex-Pennington/mARScom-station/tree/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/plans/radios) and [model selection](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/tools/radio_install.py#L144-L163). A tested driver family can make a model selectable. The flags and the site's remote-head reports describe different configurations. |
| Pin selection and verification | [Source selection](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/scripts/install.sh#L657-L674) can select a moving main branch on the first run. [Verification](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/scripts/install.sh#L1506-L1518) compares records and also checks for values not in use. Require a zero exit and check active entries separately. |
| Guide labels and data | [Guided setup](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/docs/guided-setup.md), [editor menu](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/scripts/guided_setup.py#L1188-L1277), [ARS definition](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/plans/services/amateur.json), [installed peer files](https://github.com/Alex-Pennington/mARScom-station/blob/a43ebe1fb40a8c108f674e2bccf48cd139edcf78/scripts/station_values.py), [local API](https://github.com/Alex-Pennington/mARScom-apps/blob/798c1df3649be757cb0f0cc667b2b876d735896f/appliance/docs/api.md#L2012-L2026) and [screen text](https://github.com/Alex-Pennington/mARScom-web/blob/d42e1249584e9a24458b4fb62387e1777d5b4a50/lang/ste/new/frame.json#L655-L662). This is a source comparison. A new operator has yet to walk these instructions. |
| Software interlocks | [Roadmap, item 12](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/ROADMAP.md#L182-L187) explicitly excludes a physical port pulse from a simulated key counter. [Network 26](https://github.com/Alex-Pennington/mARScom-network/issues/26) reports a stale confirmation on C8. [Network 27](https://github.com/Alex-Pennington/mARScom-network/issues/27) reports loss during database locks. See [additional limits](04-limits.md). |

## Keep three paths separate

- **C8.** The two-command setup and subsequent edit use the same terminal
  program. The [ten-step USB plan](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/docs/ten-steps.md#L1-L10)
  describes proposed screens. It is not evidence that a member image works.
- **C9.** Pending. In the 30 December 09:58 UTC coordination report the
  integration lead reported a simulated pass for the old confirmation on
  [b9a7fc5](https://github.com/Alex-Pennington/mARScom/commit/b9a7fc5260fdc8659ec3987b2038bf4b2692e28f)
  and a slow-install pass on
  [d2d087e](https://github.com/Alex-Pennington/mARScom/commit/d2d087ee0c992c9da81d9192b3f67f4c53ccb13c).
  The links identify the builds only. Do not combine the results.
  For the exact frozen build, obtain the pin set and receipt, matching
  pre-checks, core and installer results, T0 and T1, both setups, T6,
  first message after restart and
  verification of the run records from the integration lead. Preserve
  failures and skips. A change of revision requires a fresh evidence check.
- **Separate installer branch.** [Station 915a130d](https://github.com/Alex-Pennington/mARScom-station/commit/915a130d0052a6ee4852b4c4de0d336f8bcbdfad)
  has a review-only guided launcher and removal preview. Its 21 new tests
  passed in the earlier installer work. The Ubuntu rehearsal reused C7
  programs. Neither the rehearsal nor the source review proves a clean
  C8 or C9 installation. Do not add that launcher to the C8 instructions.

## Before use

- [ ] **Build owner** identifies the approved build and supplies an exact
  Station folder, index setting, restore plan and private reporting route.
  Check the physical machine and browser requirements for that build.
- [ ] **Safety reviewer** records the disposition of the
  [interlock cases](https://github.com/Alex-Pennington/mARScom/issues/67), including stale questions,
  rollback and a lost acknowledgment. Keep all radio work outside this guide.
- [ ] **Guide reviewer** checks every prompt and outcome against the chosen
  build. Exercise the [unaided acceptance test](https://github.com/Alex-Pennington/mARScom/issues/111)
  separately. It requires automatic entry into setup, correction of a
  17-character call, channel entry, a known simulated message, active
  values after both restarts and an unsupported computer that remains
  unchanged. Keep an assisted result separate. The shorter PR1 exercise
  cannot close issue 111.
- [ ] **Integration lead** tracks [offline rehearsal](https://github.com/Alex-Pennington/mARScom/issues/68),
  [clean tester and bench proof](https://github.com/Alex-Pennington/mARScom/issues/69) and
  [second operator and guide validation](https://github.com/Alex-Pennington/mARScom/issues/70).
  Record a disposition for each open claim. These are existing project
  conditions, not new qualification tests created by this draft.
- [ ] **Alex** reviews the operator screens, resolves the remaining scope
  and authorizes any distribution separately. The [readiness decision](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/ROADMAP.md#L193-L207)
  and Stage 8 remain separate from PR1.
