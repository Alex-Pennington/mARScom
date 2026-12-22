# Next roadmap · from 2026-12-22

This roadmap combines each issue's priority with what blocks it. It follows the [2026-12-22 triage](TRIAGE-2026-12-22.md). Each step names the gate that has to pass before the next step starts. Dependencies marked **(v)** were checked in code or in an issue. The ones marked **(i)** are inferred from issue text and should be confirmed when the work starts.

There are three tracks. They meet at the **station release (R1)**.

```mermaid
flowchart LR
  subgraph T["Track T · modem (modem#2 lead)"]
    T1[Full-length pass on full-110-61] --> T2[Land pin + #41 #52 on modem main]
  end
  subgraph A["Track A · offline code fixes"]
    A1[Station #41 #37 #14 #42 · Network #4 #1 · Apps #4 #16 · Web #7]
  end
  T2 --> R1
  A1 --> R1[R1 · station release: new pair on Gangleri + Har, with PR #43]
  R1 --> B[Track B · bench queue]
  T2 --> D1[mARScom #13 profile] --> D2[mARScom #14 jobs] --> D3[Station #19 offload] --> D4[Station #14 re-measure]
  T2 --> S32[Station #32: 110D/AppC content check]
  R1 --> M5[mARScom #8 e17 records] --> M6[mARScom #18 summary] --> M7[modem #2 done]
```

## Step 0 · start now, in parallel (nothing blocks these)

**Track T: modem, led by the modem#2 lead.**
1. Run the full-length conformance pass on `integration/full-110-61` (b9ffb65), on both receive paths. If it fails, a pin 62 is needed.
2. Then land the pin, with Modem #41 and #52 included, on modem main as one `--no-ff` PR, **on Alex's go**. That closes 18 PRs and Modem #11 **(v)**, plus #24 and #32, and through them mARScom #7 and #9 **(v)**.

**Track A: offline code fixes.** These can go to pool workers. None needs a station. Tracked in [ROADMAP-1222-A](ROADMAP-1222-A.md).

| Order | Issue | Why it comes here |
|---:|---|---|
| A1 | Station #41: decode never thaws after a WWV block (P1) | Live receive stops. Nothing blocks it. |
| A2 | Station #37: record each gap as an event (P2) | **Blocks** Station #30 (arecord gaps, P1) and T6 #36, #38, #39, #40 **(i)** |
| A3 | Station #14: mover in its own unit by default (P1) | **Blocks** the bench timing for #24 and #25. CPU contention confounds them **(i)** |
| A4 | Network #4: SIS decode keeps its sender (P1) | Needed for receipts and replies to live SIS traffic. Related to Web #11 **(i)** |
| A5 | Apps #4: tell the operator when c2dec is missing (P1) | Nothing blocks it |
| A6 | Web #7: clear control for the transmit gate (P1) | Core support already exists **(v)** |
| A7 | Apps #16: align the amateur.json copies and add a drift test (P1) | Lets a later shipped-table change break a test instead of a deploy |
| A8 | Network #1: unit test for the short and further address (P1) | The code is already fixed **(v)** |
| A9 | Station #42: per-station modem binary layout for all engineering choices (P2) | Har's engineering runs need it before the bench queue |
| A10 | Station #35: restore docs/test-procedure.md from 32e50cd and write t6-video.md (P2) | The bench queue cites them |

**Gate G1:** A1–A10 merged on each child's main, and the station and core pins moved in `station-pins.txt`.

## Step 1 · R1, the next station release (needs G1; Track T optional)

- Assemble a new pair from the index, then run `check-candidate.py`, T0 and T1. The bench lead deploys Gangleri and Har with `--fresh` and runs choice 6.
- Merge Station PR #43 (e17 records) with this deploy, as planned for M4 → M5 **(v)**.
- If Track T has landed by then, R1 carries the new modem main. If not, R1 goes out without it, and the modem lands in R2.

**Gate G2:** choice 6 green on both stations with the R1 pair.

## Step 2 · Track B, the bench queue on R1 (needs G2; the bench lead holds the lock)

| Order | Issue | Note |
|---:|---|---|
| B1 | mARScom #15: live read-only receiver inventory on both stations (P1) | Do it first. It tells the rest of the queue what is actually running. |
| B2 | Station #1, #3, #13, #20: RF and hardware (P1) | Independent of the code fixes. Can start on the current pair if R1 is late. |
| B3 | Station #2: wrong 110D channel label (P1) | Needs a two-channel live capture |
| B4 | Station #24, #25: ALE answer timing (P1) | **After A3 is deployed**, so CPU contention is gone first |
| B5 | Web #11: promoted send reaches Delivered (P1) | After A4 is deployed |
| B6 | Link #5: noise floor during a radio-head key (P1) | |
| B7 | Audit #9: T1 stand screens vs real kiosk (P1) | Needs A10's procedure doc |
| B8 | Station #5, #34, then #11: installer and HIL on a real radio, then other radio families (P1 → P2) | #34 is the HIL acceptance. #11 needs the other radios on the bench. |
| B9 | Stage 8 on-air hours for modem#2 (M5) | Depends on PR #43 merged in R1 |

**Gate G3:** the bench queue is reported on #20, with each issue closed or given a fix brief.

## Step 3 · offline decode, BIGBRAIN (needs Track T landed)

1. **mARScom #13 (P0):** qualify the common decode profile digest. Blocked on Modem #52 reaching main **(v)**.
2. **Station #32 (P1):** a 110D and Appendix C content check. Blocked on the modem: `reencode_check.py` has no 110D or App C path **(v)**, so the modem needs a re-encoder for both.
3. **mARScom #14 (P0):** two-worker fault test, Ansible worker docs, review by the cluster maintainers. Blocked on #13: its acceptance text requires the profile to be qualified first **(v)**.
4. **Pilot on the cluster: Alex's go.**
5. **Station #19 (P2):** turn on the recorded-decode worker by default. Needs #14 **(i)**.
6. **Station #14 (P1):** re-measure. After offload it may close outright.

## Step 4 · modem#2 close-out (needs R1 and Track T)

- mARScom #8 (e17 records) → mARScom #18 (summary page, M6) → **modem#2 done** **(v)**, per the roadmap on mARScom-modem#2.
- The 24 conformance issues close as the summary links each one to its passing record **(v)**.

## Step 5 · features and P2/P3, after G3 (in any order)

| Group | Issues | What has to come first |
|---|---|---|
| Level 0 | Apps #15 (P1) → Audit #6 (P2, live Ground Zero walk) → Contracts #3 (P2, independent client) | Apps #15 defines the field that Audit #6 walks **(i)** |
| Routing | Network #2, #3 (P2) | Need a third station for #2 |
| Link | Link #4 (LQA step in choice 6), #2 (MTU doc) | #4 changes choice 6, so schedule it with a release |
| Guide and tutorials | Apps #13 + Web #12 (one change, both repos), Contracts #7, Web #1, #4 | Apps #13 and Web #12 overlap, so land them together |
| Station P2/P3 | #4, #17, #21, #27, #6, #7, #26 · T6 video #36, #38, #39, #40 | The T6 items need A2 (#37) |
| Masked test | Station #50 | First decide whether the old-layout migration still matters now that both stations use `--fresh` |
| Ideas | Apps #1, #3 · Web #8, #10 · Link #1 · Modem #7 | No acceptance criteria yet |

## Decisions only Alex makes on this path

1. The go to land the modem pin on main (end of Track T).
2. The go for the R1 deploy, if he wants to approve it beyond the bench lead's normal choice 6 run.
3. The go for the BIGBRAIN pilot on the cluster (Step 3.4).
4. Whether Station #50's migration path still matters (Step 5).
