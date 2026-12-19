# Phase 36 · Unpaced shared CPU status latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Reproduction and evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/fbf4f9ab403b27c319e1f598375d1eae7d4585dc/phase36) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50477716760) · [Bench coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

**The opt-in spread configuration passed 288/288 timing checks.** All 48 status p95 values were below 1.946 ms. Network #6 stays open because the default layouts still miss and individual spikes remain. The launcher only affects newly launched software workloads.

## What reproduced

[All nine Phase 35 misses](https://github.com/Alex-Pennington/mARScom-audit/blob/fbf4f9ab403b27c319e1f598375d1eae7d4585dc/phase36/evidence/prior.json) were status p95. Hosted idle batches 3–8 measured 1.983–2.229 ms. Local reserve batches 1, 4 and 7 measured 3.868, 2.607 and 2.312 ms. In both layouts the foreground uses CPUs 0 and 1. Idle has one idle-policy writer per CPU. Reserve places both batch writers on CPU 1.

1. Shortening the foreground scheduling slice alone left hosted idle with 11 misses in 16 batches, the same count as its controls. Reserve passed with both foreground and writer slices shortened.
2. Switching both writers to batch scheduling at nice 10 with 100 µs slices and spreading them across CPUs 0 and 1 passed all 144 checks in the second crossover. Keeping both writers on CPU 1 missed a local status p95 at 2.919 ms. The default controls missed 17 checks.
3. A fresh 48-batch confirmation of spread at nice 10 missed two local status checks, one hosted inbox and one hosted ACK. The launcher excludes this configuration.
4. At nice 19 the spread pilot passed 96/96 checks. The final launcher settings passed another 288/288 checks across three runs. All writers kept the original continuous computation, write and sync loop without voluntary sleeps. No quota throttling was recorded in the final runs.

The evidence supports the combined settings. The separate hosted jobs ran on different machines, so these measurements cannot isolate the effect of priority alone.

## Final verification

| Run | Worst status p95 ms | Individual calls above reference | Syncs/s | Hash MiB/s | Checks |
|---|---:|---:|---:|---:|---:|
| Local | 1.593 | 16 | 94.53 | 2206 | 96/96 |
| Hosted | 1.853 | 3 | 96.95 | 1903 | 96/96 |
| Repeat | 1.842 | 7 | 96.54 | 1552 | 96/96 |

Of 4,800 fresh status connections, 26 took longer than the p95 reference. The slowest took 18.976 ms locally. Each batch measures status median and p95, O enqueue, inbox and ACK p95, and P enqueue p95. A passing percentile does not bound a single request.

All 418 outcomes matched across 17 Phase 1 profiles. Unloaded status p95 was 0.437 ms and priority P enqueue p95 was 1.400 ms. All 73 native tests, two standalone Network tests, nine evidence tests, scheduler and launcher checks passed. Layer contracts, API, 47 guide pages, scanner, controller, SIS, queue, dispatch, admission and workers passed. Five simulated Chromium scenarios covered protected-send refusal, two-way messaging, kiosk grants, relay and protected traffic. The baseline and browser tests used the unchanged foreground release. The loaded tests exercised the scheduling changes. T6 remains with the bench lead.

## Use and limits

From this index with a sibling Apps checkout at [4cdf6be](https://github.com/Alex-Pennington/mARScom-apps/commit/4cdf6be4d044fdff71729c973eebda289fb015a3), build and check the launcher.

```sh
apps=../mARScom-apps/appliance
cc -Wall -Wextra -Werror "$apps/packaging/short-slice.c" -o short-slice
bash test-unpaced.sh "$apps" ./short-slice
```

Prefix each new command with `bash unpaced-host.sh "$apps" ./short-slice spread ROLE`. Use `foreground` for the client and service, `writer0` and `writer1` for the two deferrable jobs. The latter run at nice 19 on separate CPUs shared with the foreground. The launcher requires accessible CPUs 0 and 1 and Linux custom scheduling slices. It verifies the kernel accepted the slice before exec. No system-wide settings, service defaults, station pins, durability or thresholds changed. Check background progress under local load before adoption. Other processes remain outside its control.

Run `bash verify-phase36.sh release36` with a fresh destination to verify the archived evidence and enforce the nice 19 and baseline gates. PHASE36_FULL=1 adds live software suites. PHASE36_STRICT=1 includes unsuccessful experiments and controls and returns nonzero. The separate Phase 36 workflow collects new nice 19 measurements.
