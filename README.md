# mARScom

**HF station and message appliance · Phase 0 engineering index**

This index connects the radio, link, network and application software to its interfaces, test suites and performance evidence. Start with the [audit findings](AUDIT.md), then use the [child repository plan](REPOSITORIES.md) to decide what can move. All child names are proposals. The two source trees remain authoritative.

## Source revisions

| ID | Repository | Branch | Pinned source | Tracked paths |
|---|---|---|---|---:|
| G | greybeard-ale-public | main | [9e790b61](https://github.com/Alex-Pennington/greybeard-ale-public/tree/9e790b613d5d88330b50681082e6b70f83ca57d8) | 2,733 |
| P | phoenix_nest_mars | feat/appliance-core | [f1e2d402](https://github.com/Alex-Pennington/phoenix_nest_mars/tree/f1e2d4024907cf46389875acc77d6846b5e70cc2) | 630 |

Greybeard is a public snapshot. Phoenix directs appliance work to this feature branch. These revisions are an inventory pair with two known compatibility check failures. They have not been certified together.

## Find the evidence

| Question | Index | Scope |
|---|---|---|
| What belongs to this layer? | [Group definitions](inventory/groups.csv) · [Module groups](inventory/modules.csv) | Proposed boundaries, file lists and audit questions |
| Where is an implementation? | [All files](inventory/files.csv) · [Build targets](inventory/build-targets.csv) | Every tracked path and 229 configured executable or library targets across five build trees |
| Which modes exist? | [Mode and direction](inventory/modes.csv) · [Additional profiles](inventory/profiles.csv) | 121 labels, 256 results and 36 policy or capability descriptions |
| How do components communicate? | [41 interfaces](inventory/interfaces.csv) · [55 lower-level operations](inventory/operations.csv) | Protocols, controller commands, SIS primitives, scanner commands and evidence links |
| What does the operator API expose? | [186 commands](inventory/api.csv) · [Guide comparison](inventory/guide-parity.csv) | Read or change, conditional writes, reply shapes, source mentions and parity |
| Which tests exist? | [Test files and supporting tools](inventory/test-files.csv) · [Case markers](inventory/cases.csv) | Test source, fixtures in code, runners and individual Python or web declarations where detectable |
| What selects a test? | [Harness](inventory/harness.csv) · [CTest](inventory/ctest.csv) | 100 targets, 18 component groups, five systems and 300 build-specific registrations |
| What has actually been measured? | [Historical rows](inventory/baseline.csv) · [Audit findings](AUDIT.md) | 79 recorded regression rows, historical station results and existing measurement tools |
| What would close the gaps? | [19 prioritized audit items](inventory/audit-gaps.csv) · [Method](METHOD.md) | Evidence, unanswered questions and acceptance criteria |

Use a group such as **ARQ** across the tables. Start at the interface, look up the implementation and existing test, then read the corresponding audit items. File and case tables link to pinned source. Download the larger CSVs locally for filtering if GitHub truncates the preview.

## Logical stack

| Layer | Scope | First places to inspect |
|---|---|---|
| L0 | Hardware, clock, CAT, PTT, tuner and radio head | G radio_drivers, gale_key, ldg_tuner, P stations/draws-pi |
| L1A | DSP, clock alignment, capture and engine stream | G channelizer, engine_proto, ale_engine, data_capture |
| L1B | ALE burst codecs, 110A, Appendix C and D | G openALE, ale3g tools, m110-modem, m110b-appc |
| L2A | Radio claims, scan, schedule and safety | G gale_rx, scan_driver, ale_scan |
| L2B | Link establishment and LQA | G ale_link, ale_ctl, ale_rlsu, lqa_db |
| L2C | CAS, DTS, ARQ, non-ARQ and SIS server | G s5066_node, arq_ctl, sis |
| L3 | HF networking controller, route and service choice | P route, services, ops, s5066_client |
| L4 | Queue, precedence, retry, receipt and parts | P core, store, frame, parts |
| L5 | Net and conversation lifecycle | P ops, api_ops, core. Logical responsibility spans modules |
| L6 | ACP formats, security and voice transforms | P acp126, acp127, acp201, cipher_slot, G voice adapters |
| L7 | Messaging, chat, files, BBS, forms and reporting | P compose, received, filemsg, bbs, forms, ops |
| UI and management | Kiosk, API, configuration, deployment and telemetry | G gale-web and health tools, P web_server, API handlers and settings |

These engineering labels follow the existing networking-controller and link-controller split. Some files implement several responsibilities. The [boundary decisions](REPOSITORIES.md) take precedence over a path's primary label when planning a move.
