# How to read and verify the inventory

The inventory covers every tracked path at the revisions in the [index](EARLIER-README.md). Production modules, configurations, tests, legacy software, archived experiments and imported libraries remain distinguishable. No field trials, benchmarks, transmission, dependency synchronization or source migrations were performed.

## What the counts mean

- **Files** are Git paths. Primary groups and layer ownership are proposed from path, source and build responsibilities. File classification uses rules with targeted review. Documentation and shared code inherit a contextual label. A group is a navigation aid, not proof of a call dependency.
- **Modules** group implementation files by source repository, primary responsibility and scope. Build targets come from CMake File API codemodel v2. Target inputs omit generated sources. A program can contain several groups. A test file sharing a group does not imply coverage for each member.
- **Tests** are indexed at several levels. Never sum registrations, test files, cases and harness targets. The 794 test and support rows include 518 station, 108 imported, 97 upstream, 45 historical analysis and 26 archived rows. Helpers and fixtures in code are included. Text signals only identify keywords to inspect. They do not establish that a metric is measured or enforced.
- **Case markers** are 7,405 Python test function declarations and source-line matches for literal web test calls. C++ checks are indexed by source and registration. Dynamic expansion, conditional cases, test aliases and runtime skips require runner output. Browser declarations use source lines to avoid copying test prose.
- **Harness** includes every entry under targets, components and systems in G tools/harness_targets.json. The original manifest remains authoritative for global exclusions, run-everything rules, resource locks and conditional selection. G tests/ci.py discovers 154 top-level test_*.py files, including separately run walk tests. Do not assume those files all run in each harness target.
- **CTest** lists registrations with build identity and source line. G is the top-level build (13), P appliance-core (72, including setup and alternate invocations), M m110-modem (65), C standalone m110b-appc (2), V optional upstream Codec2 (148). V includes non-appliance functionality. These are configured registrations, not measured passes. The four M unit lists were compared by exact name.
- **Modes** preserve the direction, retained result, WIP outcome, historical time and source reference fields. A and B are the ledger endpoints. Self is local decode. Related path means a family-level implementation or harness reference. It does not prove execution of a given cell. Profiles include auxiliary labels and application policies outside the directional table.
- **Interfaces** describe major boundaries, with separate inventories for all declared API commands, 36 controller dispatch names, 11 SIS primitive constants and eight scanner commands. Some operations require a configured scanner or test stand. These tables are not a catalog of every internal function, CLI flag or protocol field. API literal and test mentions are search leads. Reply shape counts use Phoenix declarations.
- **Baselines** preserve recorded values and denominators or reference sizes. Consult G tests/baseline.json for remeasurement notes, especially scan_retune. A false count per noise interval is not a percentage. Some datasets and external tools are absent from the public snapshot.

## Verification

From this directory, run the included checker against two clean checkouts at the pinned revisions.

    python3 verify.py /path/to/greybeard-ale-public /path/to/phoenix_nest_mars

The checker verifies the inventory and the expected differences. These separate source checks assess compatibility. The first passed here. Both Node commands exited 1 with the differences recorded in AUDIT.md.

    python3 -IB "$G/tools/mode_table.py" check
    node "$G/apps/gale-web/scripts/core-api.mjs" check "$P"
    node "$G/apps/gale-web/scripts/core-guide.mjs" check "$P"

For registration review configure each CMake root separately, then use the listing command below. The inventory used Linux, a CMake 3.5 policy compatibility floor, and the optional upstream Codec2 UNITTEST switch. Octave was absent. Its path was supplied as an unavailable placeholder only for listing the upstream registrations. Install the actual dependencies before executing them. The Phoenix configuration used a matching SQLite development header. Build options and dependency discovery can change registrations.

    cmake -S "$SOURCE" -B "$BUILD" -DCMAKE_POLICY_VERSION_MINIMUM=3.5
    ctest --test-dir "$BUILD" --show-only=json-v1

The two source checkouts were left clean. Historical table validation and index checks do not certify software performance. The first baseline must explicitly name hardware, conditions, selected targets, versions and unavailable fixtures.
