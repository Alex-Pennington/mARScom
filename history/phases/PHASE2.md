# Phase 2 · Interface and dependency checks

All ongoing changes belong in the mARScom repositories. Greybeard and Phoenix are read-only inputs. Their source pins are the same as [Phase 1](PHASE1.md). The assembled copies contain the reconciled API, guide and dependency checks. No migration of the radio or message runtime is required to run this release.

| Owner | Published revision | Responsibility |
|---|---|---|
| [mARScom-contracts](https://github.com/Alex-Pennington/mARScom-contracts/tree/498c5256d43d988aa976c94b81f7e1b0a1f2ba42) | 498c525 | Interface profiles, API, event schema, registry, guide hashes, SIS vectors and layer checks |
| [mARScom-apps](https://github.com/Alex-Pennington/mARScom-apps/tree/5ba6f49ca1669f76f88b7334c497b8db3bfd4cb1/guide) | 5ba6f49 | Authoritative operator guide |
| [mARScom-web](https://github.com/Alex-Pennington/mARScom-web/tree/304f3eee5d47e83175240b3ff1dc61434c6f9f12/src) | 304f3ee | Typed web client contract, guide mirror and both display profiles |
| [Greybeard input](https://github.com/Alex-Pennington/greybeard-ale-public/tree/9e790b613d5d88330b50681082e6b70f83ca57d8) | 9e790b6 | Scanner, controller, node and web build |
| [Phoenix input](https://github.com/Alex-Pennington/phoenix_nest_mars/tree/f1e2d4024907cf46389875acc77d6846b5e70cc2) | f1e2d40 | Appliance core from feat/appliance-core |

## Verify a release

Use Linux, Git, Python 3.10+ with jsonschema 4.x, Node 22 and a C++17 compiler. From the index checkout run the [verification script](verify-phase2.sh) with a new directory.

```sh
sh verify-phase2.sh ../phase2-check
cd ../phase2-check
python3 -B mARScom-contracts/check.py pair/G pair/P
```

The first command downloads pinned revisions, removes remotes from its copies, runs unit tests, assembles the two builds, checks interfaces and compares both complete Git trees with the tested release. The second check can be repeated offline after editing a disposable copy. Keep changes in the child repos and review new pins before updating the script. Use [the separate audit runner](PHASE1.md) for measurements against the original Phase 1 pins.

## Decisions and evidence

* The API lists 186 commands. The optional status.usage block now uses Usage and UsageSource on both sides. The station reports rolling counts. The guide no longer claims a 12-send cap. Apps retains all 32 Phoenix topics and 15 additional browser topics. MAIN, BBS-SETUP and RESENDS use Phoenix wording. Both display profiles reflect the corrected MAIN text.
* The gate compares generated bindings, every guide digest, 36 controller operations and eight scanner verbs. Eleven SIS frames cover bind, unbind, keepalive, data and local completion. Local completion, next-hop confirmation, frame ACK, receiver storage and operator receipt remain distinct. The delivery schema validates offline events. It does not add wire fields.
* The native policy covers 45 Greybeard files and 144 Phoenix files. It allows current cross-module includes by file and rejects new unreviewed edges and unclassified files. Static imports are checked in the controller, ARQ and SIS Python modules. Both assembled CTest projects register layer_dependencies when Python is present. The central check runs independently of CTest.
* Seven contract tests passed, including rejection of dependency, guide and event errors. Greybeard passed 14 CTests and 27 Python SIS tests. Phoenix passed test_ale_only, test_s5066, test_guide, test_sis_controller, test_core_api and the dependency test. The web build passed. The initial web suite passed 1,646 of 1,648 tests. After refreshing the two guide snapshots, all 11 tests in the affected render and API files passed on rerun.

This is a compatibility release. Existing dependency exceptions still need extraction. Runtime loading and indirect link dependencies need separate review. Hardware behavior, on-air performance and live end-to-end delivery were outside these checks. No Phase 1 numbers were replaced.
