# Phase 13 · Inbox latency and inherited backlog

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Priority decisions](PRIORITIES.md) · [Ranked backlog](inventory/priorities.csv) · [Measurements](https://github.com/Alex-Pennington/mARScom-audit/blob/d812886a3f8e90cdd1eccf01801ec9a9c234107c/phase13/README.md) · [Release verifier](verify-phase13.sh)

## Inbox decision

All six revised runs on the [dedicated GitHub VM](https://github.com/Alex-Pennington/mARScom/actions/runs/50354703992) passed the existing **20.82 ms ACP127-O inbox p95** review threshold. The maximum was 4.33 ms. Each batch used 25 messages per precedence. Both builds finished before the first trial. Each p95 stands alone.

| Median of batch p95 values | Before | After |
| --- | ---: | ---: |
| Hosted VM, six batches | 4.27 ms | 4.04 ms |
| Shared workspace, three batches | 16.16 ms | 12.23 ms |
| Traced writes, three batches | 19.56 ms | 15.45 ms |
| Traced writes plus 2 ms per disk sync, three batches | 60.68 ms | 38.79 ms |

The previous version also passed on the idle runner. Extra disk syncs while holding the station lock made delivery sensitive to storage stalls. The revised path removed about four sync calls per message in the controlled comparison. A deliberately slow disk can still exceed the review limit. The original thresholds and polling intervals remain unchanged.

[Network](https://github.com/Alex-Pennington/mARScom-network/commit/621c826923b65e387139d3bbfceab441afbb2bcf) groups the instant-loopback sender's sequence, row and event. It also groups the receiver's message, event and ACK metadata. [Apps](https://github.com/Alex-Pennington/mARScom-apps/commit/4224271824008f784364c09c7eacb41015c00023) supplies the durable transaction and event handling. The scheduler wakes after admission commits. A failed ACK insert rolls back the receive batch. A regression test checked retry and visibility from a second connection. Paced links and physical radio scheduling retain their previous behavior.

## Verification

The clean assembly rechecked 725 archived observations, 117 profiles, 11 modem and link binary hashes, dependency rules, the API and 47 guide pages. Both standalone Network suites, four queue checks and the application workflow comparison passed. All five [simulated browser cases](https://github.com/Alex-Pennington/mARScom-audit/blob/d812886a3f8e90cdd1eccf01801ec9a9c234107c/phase13/evidence/runs/browser.json) passed, including refusal without a controller, two-way messaging, EMCON revocation, relay and protected traffic. Physical testing stays with the [bench agent](https://github.com/Alex-Pennington/mARScom-station/issues/34).

All [73 native cases](https://github.com/Alex-Pennington/mARScom-audit/blob/d812886a3f8e90cdd1eccf01801ec9a9c234107c/phase13/evidence/native.csv) passed. Two fresh network replays each matched 418 baseline outcomes across 17 profiles. The ACP127-O inbox p95 was [16.68 ms](https://github.com/Alex-Pennington/mARScom-audit/blob/d812886a3f8e90cdd1eccf01801ec9a9c234107c/phase13/evidence/replay/comparison.csv) during native tests and [12.26 ms](https://github.com/Alex-Pennington/mARScom-audit/blob/d812886a3f8e90cdd1eccf01801ec9a9c234107c/phase13/evidence/repeat/comparison.csv) afterward. R and Z inbox and frame ACK p95 exceeded four review limits during concurrent testing. All four cleared on the repeat. No hard ceiling failed.

## Issue priorities

All 93 inherited issues have a [rank and rationale](inventory/priorities.csv). Seven P0 reports need verification before the affected live operations, 36 P1 items address high-impact delivery and reliability, 35 P2 items improve coverage and operations, and 15 P3 items are extensions. [The first seven checks](PRIORITIES.md) cover machine-mode authorization, service selection, trust in decoded bytes, key accounting, sealed provisioning, unkey documentation and explicit ALE confirmation.

## Repeat

Run `bash verify-phase13.sh /tmp/m13-check` in this repository with a new destination. Use `python3 check-issues.py --live` to reconcile the ranked labels with GitHub. Dispatch [Isolated inbox comparison](../../.github/workflows/inbox.yml) to rebuild the earlier and revised versions on the same runner. The [scheduled performance audit](../../.github/workflows/performance.yml) uses the new assembly and runs the direct inbox check after the complete catalog. For a local full run set PHASE13_FULL=1 and GALE_CHROME to a Chromium executable.
