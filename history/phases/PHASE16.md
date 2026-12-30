# Phase 16 · Shared-host latency

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Hosted comparison](https://github.com/Alex-Pennington/mARScom/actions/runs/50366632254) · [Measurements and interpretation](https://github.com/Alex-Pennington/mARScom-audit/tree/740f0e2f7c6f01363c0ca947a9e505126c45dd2d/phase16)

## Operating recommendation

Run timing checks after large builds and simulator jobs finish. On shared Linux machines, [coordinate competing jobs](https://github.com/Alex-Pennington/mARScom-audit/blob/740f0e2f7c6f01363c0ca947a9e505126c45dd2d/phase16/README.md#coordinating-shared-runs) with the same directory lock. The comparison still runs alongside a CPU and storage writer. The wrapper checks for available CPU capacity before starting and preserves every sample and failure.

On a GitHub VM, both releases met the original ACP127-O gates under controlled competition. The candidate made 13.7% fewer durable sync calls. The unrestricted workspace still had spikes during three concurrent compiler jobs and simulated radio tests. In a separate diagnostic, every message overlapping CPU quota throttling exceeded the 27.85 ms ACK review level. Other messages also exceeded it. [Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) stays open for overloaded hosts.

| O milestone | Hosted worst p95 | Saturated median p95 | Review above |
| --- | ---: | ---: | ---: |
| Enqueue | 2.34 ms | 10.39 ms | 9.31 ms |
| Inbox | 7.88 ms | 42.71 ms | 20.82 ms |
| Frame ACK | 10.87 ms | 51.18 ms | 27.85 ms |

## Release pins

Deploy Network and Apps together. The BBS scan now advances past outbound events without claiming those IDs. Instant loopback assigns both ACP127 serials in the durable admission transaction. Failed inserts roll back the serials. The radio submission path, SQLite durability and timing limits are unchanged.

| Repository | Revision |
| --- | --- |
| Network | [72c89b0](https://github.com/Alex-Pennington/mARScom-network/commit/72c89b0e69ba72833bb07c4f873b1f24cd88e8a2) |
| Apps | [b2b4906](https://github.com/Alex-Pennington/mARScom-apps/commit/b2b4906228e210d67d0c9265dfff580efab5b0f9) |
| Audit | [Release evidence](https://github.com/Alex-Pennington/mARScom-audit/tree/740f0e2f7c6f01363c0ca947a9e505126c45dd2d/phase16) |

Other pins carry forward from [Phase 15](PHASE15.md). The [assembly](shared-assembly.sh) pins the hosted job's sources. The [verifier](verify-phase16.sh) applies subsequent test helper renames and checks byte equality outside the test directories. The published assembly matched the local test tree.

## Reproduce

Use the [performance workflow](../../.github/workflows/performance.yml) for dependencies. Run from this checkout with a new destination, a shared local lock directory, Linux cgroup v2, CPUs 0 and 1, CMake and SQLite development headers.

```bash
bash verify-phase16.sh release16
mkdir -p locks
(cd release16 && bash ../shared-check.sh ../locks)
```

The first command checks historical observations, contracts and archived release results. The second builds the previous and current binaries and evaluates live timings. The [shared workflow](https://github.com/Alex-Pennington/mARScom/actions/workflows/shared.yml) repeats the hosted comparison and independent sync counts. [Lab validation](https://github.com/Alex-Pennington/mARScom-station/issues/34) stays with the bench agent.

## Verification

The historical release check covered 117 profiles and 11 extracted binary hashes. API, 47 guide pages, layer dependencies, controller, scanner and SIS checks passed. All 73 native tests and four queue cases passed. The application workflow matched its reference byte for byte. All five simulated browser cases passed, covering refusal, two-way delivery, EMCON revocation, relay and protected traffic.

All 418 outcomes across 17 network profiles matched Phase 1. In the separate replay after the simulator stopped, O p95 was 2.75 ms for enqueue, 13.12 ms for inbox and 19.48 ms for ACK. All three cleared the review limits. On the same machine with a busy writer sharing CPU 1, 15 of 18 candidate checks passed. Two inbox batches and one ACK batch still required review despite zero CPU quota throttling.

Moving the writer to CPU 2 on the same machine left 14 of 18 checks passing. Worst p95 reached 12.94, 54.28 and 61.15 ms. Use WORKER_CPU=2 with shared-check.sh to reproduce that placement. The next test should isolate the competing writer on a separate durable volume while recording WAL flush and scheduler delays.
