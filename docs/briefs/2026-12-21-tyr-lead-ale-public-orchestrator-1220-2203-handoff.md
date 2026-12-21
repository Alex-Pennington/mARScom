# Handoff: tyr-lead-ale-public-orchestrator-1220-2203 to its successor

Written before Saga's reboot at about 01:20Z on 2026-12-21 (kernel for the x86 cluster's lock-down check, on Alex's ruling).

## 1. Task as launched

> Repo: /home/rayven/mARScom/mARScom. Task: Drive mARScom-modem#2 (110 conformance) to done: finish #31/#33/#34/#35, run the final full-length pass on Gangleri, then e17 stage-8 hours and the summary page.

Hold the station lock. Read the previous brief `2026-12-20-tyr-lead-ale-public-orchestrator-1220-0937-handoff.md` for background. **The roadmap is the plan of record:** mARScom-modem#2 comment 7895787737 (M1 to M7, kept current).

## 2. Alex's rulings this session (all binding)

- Roadmap with milestones, posted on #2.
- **M5 (stage 8 hours):** 1 hour of e17 on air per mode on the final commit. Basis: JITC 110B Subtest 10 Table 10.4, which runs 1 h per condition. No standard on file sets on-air hours: 110D §5.3.2.5 verifies on a simulator, and §1.3 only names operational test. STANAG 4285/4539 are not on file.
- **#2 closes on the 91 runnable lines.** The 25 gap lines (#18, #19, #20) are M7, separate work.
- **Codex:** do #7 (ctest hfchansim), #8 (e17 record writer) and #9 (#32 repeatability) before Network #6, and close mARScom-network#6 (done, closed by Codex). Codex will also work the receive-chain audit issues mARScom#11 to #16 in the cloud, with PRs.
- **The x86 cluster runs M3** (the full-length pass), and **Gangleri is commissioned as an x86 cluster node** (Alex, via conformance-desk-1220 and in the cluster lead's dialog). The Gangleri shakedown was stopped for it.
- **Both receive paths count** (after Codex's audit, mARScom#10): every line needs a file-decoder record (`m110a_rx`, `appc_rx`, `m110d_rx` file mode) and a live-stream-receiver record (`m110_lan --rx-fast`, `appc_rx --stream-48k`, `m110d_rx --stream`) from the same signal.
- **Gangleri: stop all station services except gps-pps** (via conformance-desk-1220).
- **Stream-path quality gate: no fix until a standards check is done and shown to Alex** (via conformance-desk-1220, after the early stream results). Asked to choose between deliver always and flag quality, recalibrate the gate, or wait, he answered: "1 seems right but may be the way it is because of stanag, determine if this is a requirement of stanag conformance or not first". Checked so far (desk agent; its memory note is stream-rx-quality-gate.md): STANAG 5066 Annex C v1.2 §C.1.1 puts CRC error detection and the discard of bad D_PDUs in the data transfer sublayer (shall 1 and 2). It also requires a Deliver-w/-Errors mode (shall 3; re-assembly shall 11 to 14), which needs the modem to pass errored bytes up. So 5066 does not require the modem to withhold them. Source: ~/msc-handoff/standards/stanag-5066/annexC_v1_2.pdf. MIL-STD-188-110D Appendix A (the modem-DTE TCP interface, v12) has no data-quality field and no rule to withhold received data. A.5.1.2.8.2.2: "The data is sent directly to the DTE as it is decoded from the waveform" (async data-only mode); synchronous mode buffers only to hold the constant data rate. 110B's only receive-side discard is the null-character EOM pattern (110B and 110D serial EOM handling); it has no withhold clause. Gate history (lead, 01:07Z): the serial gate lives in `third_party/m110-modem/api/modem_rx.cpp` (messages at lines 1063, 1070 and 1139 on 56: worst block, decode quality, mean block; "bytes not trusted"). It came in with the extraction from Greybeard 9e790b61 (7af0387), so its reasons are in the greybeard-ale history, and it was reworked by c817b43 (MMSE quality gate, fix/m110a-gate-speed). fix/m110a-150l-mode (#31/#33) sets new floors in the same gate for 300L/150L, so any gate change must be reconciled with that branch. Still to check: the greybeard-ale history for why the gate was added, the App C clean gate's origin, and STANAG 4285/4539 (not on file). Then show Alex the result, readable, before any change.
- Alex has his own agent for this work: **conformance-desk-1220** (cwd ~/mARScom/mARScom). Something Alex tells it is his word. It tells the lead before changing branches, pins, Gangleri, stations or the cluster.

## 3. State by milestone

**M1 fixes**
- **M1a #35: done.** fix/m110d-wid2-tail 9e12e48. PR **mARScom-modem#38** against integration/full-110-56, re-audited by the lead (ctest appd 6/6 on a fresh full build; row passes at 300 s, 0/90000, EOM found; p75 regression row matches the shakedown's 20 errors).
- **M1b #31/#33:** fix/m110a-150l-mode e9a5f14 (base 0b815b7, full-110-52). The gate floors are done, with 0 false accepts in 98 runs, and the 600 s seed-1 runs pass for 150L and 300L. **Open:** the 150L 3600 s run died with "m110a_rx exit -9", cause not established (check memory: was it OOM-killed under load?). The 300L 3600 s run dies at the reboot. Pre-checks, byte identity and ctest are not run on the final code. The worker's next steps are on #31/#33. Rebase or merge question: this branch is on 52, not 56.
- **M1c #34:** fix/m110a-4800-fading 886c8d2. The new probe-fitted MMSE equaliser with soft feedback gets about 415 errors per 60 s at seed 100, against a pass line of 288. It needs about 1.5x more, then the regression checks. Status is on #34.
- **M1d stream path:** conf/stream-path be9a4e9 (from 56). `run_line.py --rx-path stream`, with tests. **The 300 s exploratory pass of all 91 lines on both paths is running detached on Gangleri** as user mint: `~/conf-stream/` (state ~/conf-stream/state, log ~/conf-stream/batch.log, `batch.py run ../state --cpus 5`). It survives the reboot. Early results, 36 of 182 units at 00:57Z (worker comment on #2: 7898139593): **7 serial fading lines pass on the file path and fail on the stream path with no bits delivered** (110A 2400L 2ms1hz/2ms5hz/5ms1hz, 110A 1200L and 600L 2ms1hz, 110B 2400L and 1200L 2ms1hz). The cause: `m110_lan`'s quality gate ("Decode quality 3.1 dB below 7.8 dB for this mode; bytes not trusted") withholds bytes that the file decoder delivers with 0 errors. **App C stream** (`appc_rx --stream-48k`) writes a payload only for a burst it calls clean, so 110B-C-9600VL-awgn failed in a 20 s local run. `m110d_rx --stream` caps a message at 120 s by default, as the station runs it, so 300 s App D lines may end with end_reason=cut. Update at 01:05Z, 59 of 182 units: file 19 pass / 9 fail, stream 6 pass / 25 fail, **paths differ on 13 lines**. The six beyond the gate seven, cause not yet examined: 110A-75L-2f-5ms-5hz (passed both paths in a 20 s local run; check its record), 110B-2400L-2f-2ms-5hz, 110B-2400L-2f-5ms-1hz, 110B-600L-2f-2ms-1hz, 110D-2400L-2f-2ms-1hz, 110D-1200L-2f-2ms-1hz. Read them with `cd ~/conf-stream && python3 -I src/conformance/batch.py summary state` (and `status state`; `run state --cpus 5` resumes). The worker's proposed titles: "m110_lan live receive withholds bytes below its quality gate on 2-path fading rows that the file decoder delivers error-free" and "appc_rx --stream-48k writes no payload for a burst its clean gate rejects at the table SNR". When the pass finishes, file each stream-only cause as one issue on mARScom-modem, and tell tyr-pi-cluster-saga that Gangleri is free, so it can enable x86-gangleri.

**M2 final pin:** integration/full-110-56 + #38 + M1b + M1c + stream path + Codex **mARScom-modem#36** (build.sh builds hfchansim, #24) + **#37** (x86/ARM64 repeatability, #32: changes serial IQ bytes on x86, so every line re-runs anyway). Note: build.sh alone also misses m110d_chan, so always run a full `cmake --build <build>/bM` after build.sh. 15 `iq_*` ctest tests fail on 56 itself; check whether #36 fixes them. Exit check: 91 lines' pre-checks and 300 s pass on both paths.

**M3 on the x86 cluster:** workload PR **greybeard-pi-cluster#22** (branch workload/modem-110-full-x86 25a1a1f) passed intake by tyr-pi-cluster-saga-1220-1430, and the four intake items are done. **Do not register the current pin**: it is file path only. Rework it to **182 tasks** (`<row>` for file, `<row>__stream` for stream; the lead chose this), re-pin to M2, then post the new job.yaml sha on the PR. It waits on the cluster's large slots (13 GiB / 6 h, up to 12 h; App C Poor timeout 36,000 s) with per-task `resources` (peak_ram_mib, timeout_seconds, scratch_mib). Nodes: Munin 2 large, Gangleri 1 large (x86-gangleri, gbx86 account, DISABLED until the lead frees Gangleri). Estimate about 87 CPU-hours per path.

**M4/M5 stage 8:** **Har has left station duty** (kvasir, on Alex's ruling; it becomes his desktop). Stations A/B move to another host later, so Gangleri needs a new e17 partner. That choice is for Alex when the cluster run is under way. Station **#43** (Codex's e17 record writer) is re-audited (4/4 tests) and accepted; merge it with the M4 deploy. Station 3326819 (e17 metadata) is not deployed yet.

**Gangleri station services are stopped** (runtime only, enabled, so a reboot of Gangleri restarts them). System units: ~/conf-run/stopped-units (12), restored by `conf-run restore`. User units, as mint: ~/conf-run/stopped-user-units (7: ale-engine, ale-scan, ale-lqa, ale-health.timer, ale-catchup.timer, greybeard-health.timer, greybeard-guide-runner.service), restored by `systemctl --user start` for each. gps-pps stays running. Restore only on Alex's word, and give the cluster lead notice to disable x86-gangleri first. The shakedown records (32 of 91 on 0b815b7) are on mARScom-modem `conformance/full-records` 1b20163. The numpy 2.1.3 pylib is at gangleri:~/conf-run/pylib-np213.

## 4. Codex (mARScom#1)

Its requests #7, #8 and #9 are delivered as modem #36 and #37 and station #43. The watch is `~/mARScom/.claude/watch/t6-watch.sh <last id>`; the last id read is 7896697965 (re-read after the reboot). Its own mARScom#10 audit issues #11 to #16 are its work. I asked it on #10 to base receiver changes on 56 and to say whether conformance results change.

## 5. Sessions

- tyr-pi-cluster-saga-1220-1430: cluster controller lead. Tell it before any Pi or x86 re-pin, and give it Gangleri windows.
- conformance-desk-1220: Alex's agent (see §2).
- tyr-ale-old (the previous lead, renamed): its #31/#33 and #34 workers end at the reboot. Both branches are pushed. Dispatch fresh workers on #31/#33 and #34 from the issue comments.
- Worktrees: mARScom-modem/.claude/worktrees/{m110d-wid2, conf-stream, m110a-mode, m110a-4800, pin-*}; greybeard-pi-cluster/.claude/worktrees/modem-110-full-x86; mARScom-station/.claude/worktrees/pr43-audit (the guard refuses its removal because its HEAD is a PR ref; remove it after #43 merges).

## 6. First steps for the successor

1. Read this brief, the roadmap (#2 comment 7895787737), ~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md, and the memory files.
2. Check Gangleri's stream pass (`ssh gangleri 'tail ~/conf-stream/batch.log'`) and read its result when done.
3. Dispatch fresh workers on #31/#33 (the -9 kill on the 150L 3600 s run, then the 3600 s runs and regression) and #34 (close the 1.5x gap), each in its existing worktree.
4. Restart the mARScom#1 watch.
5. When M1 is done, build M2, rework PR #22 to 182 tasks on M2, and register it once large slots land.
