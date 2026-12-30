# PR1 | Alpha test review

**Draft for Alex and the integration lead · 30 December 2026 · Hold for review**

Can a new operator install the station, change a setting and tell which
values are in use after a restart? The two development stations do not
answer that question. This package proposes a first test on a spare computer
with **no radio connected**. The test ends with a report.

**These drafts still describe candidate 8.** The branch now holds candidate 10. Its setup program,
Station Setup, has different questions and commands. Do not follow the guide with candidate 10.
[PR1.md](../../PR1.md#install-pr1) has the installation text for candidate 10.

Candidate 8 (C8) is the historical baseline. Candidate 9 (C9) was pending when the drafts were made.
This draft makes no release decision. Alex decides when Stage 8 starts.

## Read in this order

| Draft | Review question |
| --- | --- |
| [Alpha tester brief](01-brief.md) | Can a tester decide whether to take part? |
| [Skywave Proofs page update](02-proofs.md) | Which results belong to which build and test conditions? |
| [Computers, systems and devices](03-support.md) | Which combinations fit this exercise? |
| [Known limits and stop conditions](04-limits.md) | When must an operator stop, and what should they record? |
| [Alpha test guide](05-guide.md) | Can a new operator follow the steps without help? |
| [Plain text report form](06-report.txt) | Can the reviewer distinguish a failure, a skipped step and a result obtained with help? |
| [Evidence and open decisions](07-evidence.md) | Which facts did this review check? Which claims still need proof? |

## Review decision

**These are drafts. Do not use them for a test and do not give them to testers.**
They are on this branch for review only. Before any tester receives a copy, identify the
approved build, recheck the guide against that build and provide a private
report route. The [review checklist](07-evidence.md#before-use) records the
other gaps. The form contains no real station information.

The [index at 16fe76bc](https://github.com/Alex-Pennington/mARScom/tree/16fe76bcfae47f6c5429a308bca0c5af77e59ce1)
is the source for this review.
The candidate's assembly records are older than that documentation change.
The [roadmap](https://github.com/Alex-Pennington/mARScom/blob/16fe76bcfae47f6c5429a308bca0c5af77e59ce1/ROADMAP.md#step-2-complete-the-open-conditions)
places the brief and proofs update in Step 2, item 15. The real tester
installation and screen review are separate items.

The drafts are older than the `pr1` branch and than the C8 cloud test of 30
December. In that test the C8 installer stopped at stage 4 on a slow virtual
machine, with 80 of 82 core tests passed. Add that result before use.

Only documentation changed. The separate installer work at
[915a130d](https://github.com/Alex-Pennington/mARScom-station/commit/915a130d0052a6ee4852b4c4de0d336f8bcbdfad)
remains under review. These drafts do not assume it ships with C8 or C9.
