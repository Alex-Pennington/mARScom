# Progress

## 2026-12-22

Session: marscom-candidates-1222 (pool job, dispatched by tyr-marscom-audit-1222-e3d7).

### What changed

Build five suite verification candidates, not releases, each pushed to Saga as its own branch off main:

- `cand/1222-base` pins every child at its main. It maps the new station docs `docs/bigbrain.md`, `docs/receiver-inventory.md` and `docs/receiver-replay.md`. It also maps `docs/station-controller.md` and `docs/rx-scheduler.md`, which station fixes edit and which the map previously left to the frozen base copy.
- `cand/1222-a1` is base with Station a4b5be3 (station#41).
- `cand/1222-a2` is base with Station 0a1c0af (station#37), plus the map lines for its five new files.
- `cand/1222-a3` is base with Station bad1e8d (station#14).
- `cand/1222-a4` is base with Network a0f973e (network#4). Only the core moves.

Each branch changes `station-pins.txt` and regenerates `station-candidate.json`; base and a2 also change `station-files.txt`. The assembly epoch in `station-tree.py` stays unchanged and no check changes.

Six files on the child mains stay unmapped because station main's `tools/harness_targets.json` has no entry for them. Mapping them fails `harness.py check-path-map` with `unmapped: <path>`. The files are station `tests/test_bigbrain.py`, `tests/test_m110d_stream.py` and `tools/bigbrain.py`; link `tests/ale_rx_timing_test.py`; and modem `tests/test_air.py` and `tools/air.py`. Leaving them out was the coordinator's ruling, and the coordinator files the station issue.

### Verified

- `bash prepare-suite.sh <fresh dir> <greybeard clone at 76d5c2b9> <phoenix clone at f1e2d40>` ran twice per branch, each time in a fresh directory. All ten runs exited 0, printing `Offline source match` (check-candidate.py) and `PASS paired release, seven negative cases and deployment bundle heads` (test-candidate.py). Both runs of each branch produced the same station and core IDs:

| Branch | Station | Core |
|---|---|---|
| base | fb3765b14a89428b1ee71445b4087a024f51d0e2 | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a1 | c99a13289124218ba6200f84ab6c6274116d2f4b | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a2 | 63300ec1f07ec23752ba05fd2e0babb315cb7331 | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a3 | 79f5b62adfb49d5c28d36685de6e16ebdf270dab | 4854d9be1dba761ad3b1022164b8413795a55b9c |
| a4 | fb3765b14a89428b1ee71445b4087a024f51d0e2 | 7c709d96ef1cfc4c995f48c1970ff0a0f60102fa |

- At wrap time, each branch's receipt digests were checked against its `station-pins.txt` and `station-files.txt` (sha256 of `git show <branch>:<file>`). All five match, exit 0.

### Next

- The four fix workers verify their fixes against these candidates and run the harness themselves.
- The six unmapped files need `harness_targets.json` entries on station main. The coordinator files that issue in mARScom-station.
