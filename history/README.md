# History

These files show how the project came to its present state. They are records. For the current plan, read the [roadmap](../ROADMAP.md).

## Moved files

The files below were at the root of this repository until 2026-12-30. They are now in [phases](phases) with the same names. Only the old `README.md` has a new name, `EARLIER-README.md`. The folder `inventory` moved with them.

To correct an old link, put `history/phases/` before the file name. For example, `blob/main/PHASE51.md` is now `blob/main/history/phases/PHASE51.md`. Links that contain a commit number still work.

## Start here

- [Earlier README](phases/EARLIER-README.md): the full front page until 2026-12-30, with the notes of all earlier releases.
- [Progress log](phases/PROGRESS.md), 2026-12-22 to 2026-12-26.
- [Phase 0 findings](phases/AUDIT.md) and [how to read the inventory](phases/METHOD.md). The tables are in [inventory](phases/inventory).
- [phase30](phase30): the release files of phase 30. An old script uses them.

The work on delivery and status latency stopped on 2026-12-22. The timing "failures" in phases 33 to 51 are review flags, not faults. The earlier README gives the reason.

## Phase reports

- [Phase 1](phases/PHASE1.md): Offline reference measurements
- [Phase 2](phases/PHASE2.md): Interface and dependency checks
- [Phase 3](phases/PHASE3.md): Modem and link extraction
- [Phase 4](phases/PHASE4.md): Station extraction
- [Phase 5](phases/PHASE5.md): Network extraction
- [Phase 6](phases/PHASE6.md): Application host
- [Phase 7](phases/PHASE7.md): Operator interface
- [Phase 8](phases/PHASE8.md): Integrated station tests
- [Phase 9](phases/PHASE9.md): Resolving loopback inbox latency
- [Phase 10](phases/PHASE10.md): Automated performance audits
- [Phase 11](phases/PHASE11.md): Audit coverage and timing investigation
- [Phase 12](phases/PHASE12.md): Timing isolation and bench handoff
- [Phase 13](phases/PHASE13.md): Inbox latency and inherited backlog
- [Phase 14](phases/PHASE14.md): Safety and authorization
- [Phase 15](phases/PHASE15.md): Network #6 timing
- [Phase 16](phases/PHASE16.md): Shared-host latency
- [Phase 17](phases/PHASE17.md): SQLite WAL and storage contention
- [Phase 18](phases/PHASE18.md): BBS scan and inbox latency
- [Phase 19](phases/PHASE19.md): Shared-host dispatch
- [Phase 20](phases/PHASE20.md): Shared-host request traces
- [Phase 21](phases/PHASE21.md): Bounded workers and message lookup
- [Phase 22](phases/PHASE22.md): ACK scheduling and status under writer load
- [Phase 23](phases/PHASE23.md): CPU placement under writer load
- [Phase 24](phases/PHASE24.md): Status and ACK observation under load
- [Phase 25](phases/PHASE25.md): Receiver and sender poll latency
- [Phase 26](phases/PHASE26.md): Receiver wakeups, inbox setup and enqueue latency
- [Phase 27](phases/PHASE27.md): Startup status, scheduling and durable commits
- [Phase 28](phases/PHASE28.md): Scheduler and WAL delays in Network #6
- [Phase 29](phases/PHASE29.md): Sender dispatch, loopback modem and receive callbacks
- [Phase 30](phases/PHASE30.md): ACK mutex contention and shared-host status latency
- [Phase 31](phases/PHASE31.md): Idle scheduling and compact CPU delivery
- [Phase 32](phases/PHASE32.md): Timing reviews and background throughput
- [Phase 33](phases/PHASE33.md): Network #6 CPU isolation and priority P
- [Phase 34](phases/PHASE34.md): Priority P under writer load
- [Phase 35](phases/PHASE35.md): Status latency on shared CPUs
- [Phase 36](phases/PHASE36.md): Unpaced shared CPU status latency
- [Phase 37](phases/PHASE37.md): Individual status latency
- [Phase 38](phases/PHASE38.md): Correlated status timing
- [Phase 39](phases/PHASE39.md): Status handler and worker timing
- [Phase 40](phases/PHASE40.md): SQLite statement reuse
- [Phase 41](phases/PHASE41.md): SQLite steps, preemption and startup
- [Phase 42](phases/PHASE42.md): Status locks, SQLite cursor work and BBS startup
- [Phase 43](phases/PHASE43.md): BBS startup, receipt counts and delivery commits
- [Phase 44](phases/PHASE44.md): API admission, worker scheduling and dispatch
- [Phase 45](phases/PHASE45.md): Socket delays, route selection, address resolution and delivery
- [Phase 46](phases/PHASE46.md): Polling, route CPU and SQLite durability
- [Phase 47](phases/PHASE47.md): Gangleri delivery and status latency
- [Phase 48](phases/PHASE48.md): Gangleri WAL flushes and scheduler delay
- [Phase 49](phases/PHASE49.md): Independent writer storage
- [Phase 50](phases/PHASE50.md): WAL latency on shared Munin
- [Phase 51](phases/PHASE51.md): WAL allocation and status latency

## Other reports

- [CONFIRM46.md](phases/CONFIRM46.md), [READS46.md](phases/READS46.md), [WRITES46.md](phases/WRITES46.md): work after phase 46.
- [PRIORITIES.md](phases/PRIORITIES.md): issues that came from the two earlier projects, phase 13.
- [STORAGE-RUNNER.md](phases/STORAGE-RUNNER.md): storage test, phase 17.
- [PI-MODEM.md](phases/PI-MODEM.md): modem tests on the Raspberry Pi cluster.

## Scripts and data

The scripts rebuild and check one old phase each. They call each other by name, so keep them in one folder. Start them from `history/phases`, for example `bash verify-phase9.sh /path/to/new-folder`. They get old versions from the network. They are not for a station.

`download-source.sh` in that folder is a link to the file at the root, because the current build uses it too. The workflows of the old phases are in [.github/workflows](../.github/workflows). They use the new paths. GitHub Actions are off for this repository, so they do not run.

All moved scripts and data files:

- Verify a phase: [verify-phase2.sh](phases/verify-phase2.sh), [verify-phase3.sh](phases/verify-phase3.sh), [verify-phase4.sh](phases/verify-phase4.sh), [verify-phase5.sh](phases/verify-phase5.sh), [verify-phase6.sh](phases/verify-phase6.sh), [verify-phase7.sh](phases/verify-phase7.sh), [verify-phase8.sh](phases/verify-phase8.sh), [verify-phase9.sh](phases/verify-phase9.sh), [verify-phase10.sh](phases/verify-phase10.sh), [verify-phase11.sh](phases/verify-phase11.sh), [verify-phase12.sh](phases/verify-phase12.sh), [verify-phase13.sh](phases/verify-phase13.sh), [verify-phase14.sh](phases/verify-phase14.sh), [verify-phase15.sh](phases/verify-phase15.sh), [verify-phase16.sh](phases/verify-phase16.sh), [verify-phase17.sh](phases/verify-phase17.sh), [verify-phase18.sh](phases/verify-phase18.sh), [verify-phase19.sh](phases/verify-phase19.sh), [verify-phase20.sh](phases/verify-phase20.sh), [verify-phase21.sh](phases/verify-phase21.sh), [verify-phase22.sh](phases/verify-phase22.sh), [verify-phase23.sh](phases/verify-phase23.sh), [verify-phase24.sh](phases/verify-phase24.sh), [verify-phase25.sh](phases/verify-phase25.sh), [verify-phase26.sh](phases/verify-phase26.sh), [verify-phase27.sh](phases/verify-phase27.sh), [verify-phase28.sh](phases/verify-phase28.sh), [verify-phase29.sh](phases/verify-phase29.sh), [verify-phase30.sh](phases/verify-phase30.sh), [verify-phase31.sh](phases/verify-phase31.sh), [verify-phase32.sh](phases/verify-phase32.sh), [verify-phase33.sh](phases/verify-phase33.sh), [verify-phase34.sh](phases/verify-phase34.sh), [verify-phase35.sh](phases/verify-phase35.sh), [verify-phase36.sh](phases/verify-phase36.sh), [verify-phase37.sh](phases/verify-phase37.sh), [verify-phase38.sh](phases/verify-phase38.sh), [verify-phase39.sh](phases/verify-phase39.sh), [verify-phase40.sh](phases/verify-phase40.sh), [verify-phase41.sh](phases/verify-phase41.sh), [verify-phase42.sh](phases/verify-phase42.sh), [verify-phase43.sh](phases/verify-phase43.sh), [verify-phase44.sh](phases/verify-phase44.sh), [verify-phase45.sh](phases/verify-phase45.sh), [verify-phase46.sh](phases/verify-phase46.sh), [verify-reads46.sh](phases/verify-reads46.sh), [verify-writes46.sh](phases/verify-writes46.sh), [verify.py](phases/verify.py)
- Prepare a workspace: [prepare-admission44.sh](phases/prepare-admission44.sh), [prepare-admission45.sh](phases/prepare-admission45.sh), [prepare-admission46.sh](phases/prepare-admission46.sh), [prepare-admission.sh](phases/prepare-admission.sh), [prepare-commits.sh](phases/prepare-commits.sh), [prepare-compact.sh](phases/prepare-compact.sh), [prepare-confirm46.sh](phases/prepare-confirm46.sh), [prepare-correlated.sh](phases/prepare-correlated.sh), [prepare-delivery.sh](phases/prepare-delivery.sh), [prepare-dispatch.sh](phases/prepare-dispatch.sh), [prepare-handler.sh](phases/prepare-handler.sh), [prepare-handlers.sh](phases/prepare-handlers.sh), [prepare-handoff.sh](phases/prepare-handoff.sh), [prepare-host46.sh](phases/prepare-host46.sh), [prepare-inbox.sh](phases/prepare-inbox.sh), [prepare-isolation.sh](phases/prepare-isolation.sh), [prepare-loaded.sh](phases/prepare-loaded.sh), [prepare-locks.sh](phases/prepare-locks.sh), [prepare-observation.sh](phases/prepare-observation.sh), [prepare-owners.sh](phases/prepare-owners.sh), [prepare-paced.sh](phases/prepare-paced.sh), [prepare-placement.sh](phases/prepare-placement.sh), [prepare-reads46.sh](phases/prepare-reads46.sh), [prepare-reserve.sh](phases/prepare-reserve.sh), [prepare-slice.sh](phases/prepare-slice.sh), [prepare-sqlite.sh](phases/prepare-sqlite.sh), [prepare-startup.sh](phases/prepare-startup.sh), [prepare-steps.sh](phases/prepare-steps.sh), [prepare-storage.sh](phases/prepare-storage.sh), [prepare-tail.sh](phases/prepare-tail.sh), [prepare-throughput.sh](phases/prepare-throughput.sh), [prepare-workers.sh](phases/prepare-workers.sh), [prepare-writes46.sh](phases/prepare-writes46.sh)
- Assemble: [ack-assembly.sh](phases/ack-assembly.sh), [assemble-phase3.py](phases/assemble-phase3.py), [dispatch-assembly.sh](phases/dispatch-assembly.sh), [inbox-assembly.sh](phases/inbox-assembly.sh), [loopback-assembly.sh](phases/loopback-assembly.sh), [scan-assembly.sh](phases/scan-assembly.sh), [shared-assembly.sh](phases/shared-assembly.sh), [workers-assembly.sh](phases/workers-assembly.sh)
- Start on selected processors: [isolated-host.sh](phases/isolated-host.sh), [qualified-host.sh](phases/qualified-host.sh), [shared-host.sh](phases/shared-host.sh), [unpaced-host.sh](phases/unpaced-host.sh)
- Confirm and diagnose: [confirm46.sh](phases/confirm46.sh), [confirm47.sh](phases/confirm47.sh), [confirm48.sh](phases/confirm48.sh), [confirm49.sh](phases/confirm49.sh), [confirm50.sh](phases/confirm50.sh), [diagnose47.sh](phases/diagnose47.sh)
- Other: [check-issues.py](phases/check-issues.py), [compare-phase5.py](phases/compare-phase5.py), [phase5-loopback.csv](phases/phase5-loopback.csv), [pi-modem-short.json](phases/pi-modem-short.json), [shared-check.sh](phases/shared-check.sh), [station-offline.sh](phases/station-offline.sh), [storage-check.sh](phases/storage-check.sh), [test-confirm47.sh](phases/test-confirm47.sh), [test-reserve.sh](phases/test-reserve.sh), [test-separated.sh](phases/test-separated.sh), [test-unpaced.sh](phases/test-unpaced.sh)
