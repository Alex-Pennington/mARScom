# Phase 13 · Inherited backlog

[Ranked issues with reasons and source links](inventory/priorities.csv) · [Original migration register](inventory/parent-issues.csv) · [Live P0 search](https://github.com/issues?q=user%3AAlex-Pennington+is%3Aissue+is%3Aopen+label%3AP0)

The register covers the 76 Greybeard and 17 Phoenix reports inherited in Phase 12. Priority sets the order for verification and remediation. An inherited report may already be addressed by the extracted code. Reproduce against the pinned release, attach evidence and reconcile the issue before closing it. The Phase 12 bench work order and Network latency investigation are tracked separately.

| Priority | Count | Decision rule |
| --- | ---: | --- |
| P0 | 7 | Check before affected live operations. A failure could authorize the wrong transmission, pass untrusted content, disclose protected settings or undermine safe unkeying. |
| P1 | 36 | Address next. Delivery, attribution, receive outages, operational controls and deployment or acceptance blockers take precedence over extensions. |
| P2 | 35 | Improve diagnostics, coverage, interoperability evidence and operator reliability. |
| P3 | 15 | Schedule optional integrations and expanded capabilities after their prerequisites. |

Within each tier the rank favors direct operator impact and work that unblocks other checks. Review independent issues in parallel where practical. The ranking is a triage judgment. It does not establish exploitability, frequency or a confirmed defect in the extracted version.

## First seven checks

[Phase 14 software dispositions](PHASE14.md) cover all seven reports below. Counts and ranks here preserve the original triage snapshot. Physical validation remains with [the bench agent](https://github.com/Alex-Pennington/mARScom-station/issues/34).

| Rank | Child issue | Evidence required |
| ---: | --- | --- |
| 1 | [Network #5](https://github.com/Alex-Pennington/mARScom-network/issues/5) | In simulation, grant and revoke machine mode around held receipts. Verify that a grant cannot drain unauthorized traffic and revocation blocks the next key. |
| 2 | [Apps #9](https://github.com/Alex-Pennington/mARScom-apps/issues/9) | Use conflicting book and orderwire services. Observe the selected service at the fake controller and reject unauthorized routing. |
| 3 | [Station #22](https://github.com/Alex-Pennington/mARScom-station/issues/22) | Inject a modem result marked untrusted and verify that no payload crosses the core boundary. |
| 4 | [Station #9](https://github.com/Alex-Pennington/mARScom-station/issues/9) | Switch services mid-window and reconcile each simulated key with its originating service, cap and log. |
| 5 | [Apps #11](https://github.com/Alex-Pennington/mARScom-apps/issues/11) | Trace synthetic startup packs down every route. Verify sealing and check artifacts for disclosure. |
| 6 | [Station #8](https://github.com/Alex-Pennington/mARScom-station/issues/8) | Reconcile the documented unkey action with the driver's actual wire behavior using a fake port. Give corrected steps to the bench agent. |
| 7 | [Apps #6](https://github.com/Alex-Pennington/mARScom-apps/issues/6) | Exercise confirmed, absent and malformed ALE consent using the fake controller. Check the AMD field and validate refusal before queue mutation. |

## Ownership

| Child | P0 | P1 | P2 | P3 |
| --- | ---: | ---: | ---: | ---: |
| Apps | 3 | 2 | 4 | 3 |
| Audit | 0 | 2 | 7 | 0 |
| Contracts | 0 | 3 | 3 | 0 |
| Link | 0 | 1 | 3 | 1 |
| Modem | 0 | 4 | 6 | 2 |
| Network | 1 | 4 | 0 | 0 |
| Station | 3 | 16 | 10 | 4 |
| Web | 0 | 4 | 2 | 5 |

Run `python3 check-issues.py` to check all 93 identities and ranks against the immutable migration register. With authenticated GitHub CLI access, `python3 check-issues.py --live` also checks backlinks and priority labels and reports parent issue drift. Update the ranked register alongside any changes to priorities.
