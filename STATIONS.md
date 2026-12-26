# mARScom station release and test harness

[Bench coordination in issue 20](https://github.com/Alex-Pennington/mARScom/issues/20) (succeeds [issue 1](https://github.com/Alex-Pennington/mARScom/issues/1)) · [Pair receipt](station-candidate.json) · [Owner map](station-files.txt) · [Pinned children](station-pins.txt)

The index composes and identifies a release. Edit the owning child, review the diff, then refresh the pins and reproduce the pair twice before publishing a new receipt. Never edit generated checkouts. Station owns controller commands, menu, preflight, station tests and the fresh gate. Audit owns cross-layer CI and integration tests. Web owns browser fixtures. Harness owns the T6 steps, their tests and the walks of their browser specs (the owner `harness` in the owner map). Modem, Link, Apps and Contracts supply their own sources and checks. Apps assembles the appliance with Network and Contracts. Historical audit replay uses the frozen Phase 30 recipe.

## Ownership checks

The assembly covers all 323 tracked files under station `tests/` and six `scripts/test_*` entries. A missing test owner or duplicate destination fails assembly. Some station test tools require other layers at run time. Their owners store these in `integration/` or Audit’s `harness/` and the index restores their run paths. Keep native layer tests runnable independently. Keep cross-layer orchestration in Audit. Legacy support files outside the map still come from the two frozen base commits, except the station base files that [station-removed.txt](station-removed.txt) lists. The assembly deletes those, because a child no longer has them.

Phase 32 preserves the timestamp of the first paired assembly so moving identical files between owners keeps both generated IDs stable. For a new release, record the new assembly epoch in station-tree.py, compare both trees and parent IDs, then regenerate the receipt and verify a fresh build from the published pins.

## Build and verify

Use Linux with Git, Python 3.12 and Node. Start from the index checkout. Supply an unused directory outside system temp and two local public clones containing the exact base objects listed in the receipt. The previous Phase 21 workspace provides these read-only inputs. Neither legacy repository is fetched, updated or pushed. The generated trees retain legacy support files and station paths. No Saga checkout supplies the test core.

```sh
bash prepare-suite.sh release32 /path/to/greybeard-ale-public /path/to/phoenix_nest_mars
bash suite-harness.sh release32 plan t0 t1
bash suite-harness.sh release32 preflight t0 t1
bash suite-harness.sh release32 run t0 t1
```

Preparation fetches nine pinned child commits and checks the map, contracts, local receipt and Git bundle targets. The generated commits are local descendants of the two recorded bases. The local harness uses station-core/P at marscom-release. It disables result reuse, remote archive execution and legacy mode table writes. Use the bench environment for test dependencies, short runtime scratch, private station configuration, slot and station locks. Store evidence outside the tracked trees. Repeat both tiers for this candidate. Earlier T0 and dry runs cover different inputs.

## Bench only

Check the live published pair before the read-only preview. From release32/station with normal bench inputs run

```sh
python3 -IB tools/suite_release.py
bash scripts/deploy_station.sh --fresh --dry-run --host gangleri
bash scripts/deploy_station.sh --fresh --dry-run --host har
```

The suite fresh path reads the receipt and pin digest from mARScom main over HTTPS. It checks both commit IDs, trees, direct parents, tracked cleanliness and the core branch. It refuses mismatches, legacy pins, private switches and a source outside the exact base or target, including the Draws checkout when present. The paired check replaces Saga main ancestry for this fresh path only. Ordinary legacy deployment and ancillary guide and mars-suite sync rules remain separate. A preview reads station state over SSH and can create local logs and bundles. It does not send a payload, prove readiness or run T2.

Gangleri and Har are development stations. Post the build and drift checks, T0 and T1 results, published pair check and both previews in issue 20. Stop on any mismatch. The bench agent owns live work under the operator’s direction, including fresh deployment to both stations followed by choice 6. Keep locks and station interlocks in force. Each host moves separately. Verify both before paired testing. The harness does not require a rollback report.

## Issue 3 · Engineering e17

Use the [station runbook](https://github.com/Alex-Pennington/mARScom-station/blob/bce07e44a030e8e9f0281d9fe34abac967adeafa/docs/harness.md#engineering-e17--bidirectional-modem-payloads) in the assembled pair. Only the bench lead operates the station under the existing menu lock and engineering gates. The e17 candidate changed the menu, its wrapper, tests and documentation. It left the appliance source tree unchanged. Coordinate installation and results through [issue 20](https://github.com/Alex-Pennington/mARScom/issues/20).

Both directions require the opposite station’s own SDR. Har’s RTP receiver is outside this measurement. Each authorized dummy-load burst passes through gale_tx, eng_gates and the e15 handshake. A mode-specific receiver must recover the entire fresh test marker. No ALE negotiation, link protocol, queue or messaging operation carries it. Use only service-enabled modes. An unavailable receiver, expired budget or gate refusal stops the run. Treat a null result as unmeasured. Do not publish local logs, station identifiers beyond the agreed aliases, or channel details.

[Modem file preflight](https://github.com/Alex-Pennington/mARScom-modem/tree/0f017ce#on-air-modem-only-harness) is separate from station operations. The [Pi cluster pilot](https://github.com/Alex-Pennington/greybeard-pi-cluster) currently accepts synthetic BPSK. Future conformance workers can replay identical test vectors and compare build revisions, case IDs, payload results, runtime and memory across architectures. Keep all Pi tasks off the keying path. No cluster job or deployment is part of this release.

The e17 burst ID joins private keyer and recorder results. Preserve the live CAT samples, playback drive, clock and PTT timings, gain, loss, clipping and decoder metrics described in the station runbook. Report missing sensors as unavailable. Meter bars are relative scales. The printed result contains only the burst ID, direction, mode, exact verdict and exit status.
