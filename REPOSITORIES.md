# Child repository plan

[Alex-Pennington/mARScom](https://github.com/Alex-Pennington/mARScom) is the main index. Keep the two current implementations in place while collecting baselines. The index should record each child's owner, supported layers, contract versions, tested commits, build command, evidence link and release status. Define an appliance release by a tested set of revisions, never by several floating branches.

## Migration sequence

All eight repositories exist under Alex-Pennington. The sequence below describes when to start work in each. A family in the CSV files denotes a functional destination. It does not authorize copying or moving that file.

| When to start | Repository | Owns | Gate before moving implementation |
|---|---|---|---|
| After reviewing Phase 0 | [mARScom-contracts](https://github.com/Alex-Pennington/mARScom-contracts) | Versioned interface schemas, result vocabulary and sanitized conformance vectors | Agree on authoritative status.usage shape, API compatibility policy, and SIS local completion semantics |
| At the start of Phase 1 | [mARScom-audit](https://github.com/Alex-Pennington/mARScom-audit) | Test catalog, reproducible manifests, offline runners, metric aggregation and comparisons | Import existing rows with provenance. Run against both original trees without duplicating protocol code |
| After baseline | [mARScom-modem](https://github.com/Alex-Pennington/mARScom-modem) | DSP, modem adapters, 110A, Appendix C and D, modem-side Appendix A and channel tests | Replay scores, timing and imported license records preserved |
| After baseline | [mARScom-link](https://github.com/Alex-Pennington/mARScom-link) | ALE word and burst paths, link state, LQA, 5066 node, CAS, DTS, ARQ and server SIS | Byte vectors, link-state replay, impairment and throughput comparisons agree |
| After link contracts | [mARScom-station](https://github.com/Alex-Pennington/mARScom-station) | Hardware, clock, scanner, capture, scheduling, controller, interlocks, radio head and deployment | Fake hardware, control socket, refusal and recovery tests pass without a second radio authority |
| After SIS parity | [mARScom-network](https://github.com/Alex-Pennington/mARScom-network) | HFNC, address and routing policy, driver adapters, queue, precedence, retries and receipt policy | Both SIS transports and simulated failure paths reconcile across versions |
| After queue boundary | [mARScom-apps](https://github.com/Alex-Pennington/mARScom-apps) | Sessions, ACP, message and file workflows, BBS, voice payloads, forms, store and API host | Isolated storage, migration, training and end-to-end message tests pass |
| After API and guide parity | [mARScom-web](https://github.com/Alex-Pennington/mARScom-web) | Operator terminal, client, browser tests and generated bindings | Both copy checks pass and stub, real-core and roundtrip flows agree |

Keep the legacy Phoenix CP, SMLinux and propagation code in Phoenix until there is a separate migration case. Keep original licenses and import revisions with code. The modem import record identifies the Greybeard copy as the maintained tree. Do not restart from the frozen upstream project. Keep external reference codecs outside public children.

## Agent repository

[mARScom-agents](https://github.com/Alex-Pennington/mARScom-agents) was added on 2026-12-28. It holds the instructions, roles and tools of the AI agents that work on these repositories. It holds no product code, so it has no migration gate and is not part of an appliance release pin.

## Boundaries requiring a split inside files

| Current location | Proposed ownership decision | Test that protects the split |
|---|---|---|
| G tools/gale_rx.py | Station owns claims, radio access and scheduling. Delegate link protocol and waveform processing behind adapters. | test_gale_rx, test_controller_layers, test_gale_rx_controller |
| G tools/sis.py, arq_ctl.py and src/s5066_sis.h | The station retains peer authorization and dispatch. Link owns node and protocol behavior. Contracts owns vectors. | test_sis, s5066_sis_test, test_arq_ctl |
| G tools/gale_tx.py and payload_modes_leg.py | Modem reports supported profiles. Station applies the service allowlist. Audit records effective selection and exclusions. | test_gale_tx, test_payload_modes_leg, test_mode_table |
| P src/s5066_client.cpp | Network owns the direct TCP client and controller Unix client. Preserve different confirmation policies. | test_s5066 and test_sis_controller |
| P src/gale_key.cpp and tuner.cpp | These are Phoenix-side clients. Keep the clients above the station boundary even though the functions are labeled L2A or L0. | test_gale_key, test_tuner |
| P src/core.cpp and store.cpp | Network owns delivery policy. Apps supplies persistence via a narrow transactional interface. Do not split one transition across independent database writers. | test_core, test_badday, test_qsl_any, test_receipt_address |
| P src/ops.cpp and api_ops.cpp | Separate address and net policy from check-in sessions, duty UI and reports. | test_ops, test_sched, test_route_next |
| P src/bundle.cpp and parts.cpp | Startup bundle contents belong to applications. Numbered message parts are distinct from SIS pieces and DTS segments. | test_parts and test_crypto |
| P pna_ale and pna_core | Retain compatibility targets until narrow targets link independently. Keep PNA_ALE_ONLY and the existing messaging guard. | test_ale_only and test_core_api |
| G apps/gale-web and P api/core-api.json | Generate bindings from one approved contract. Keep guide content in the application source and test its versioned copy. | core-api.mjs check, core-guide.mjs check, core-api.test.ts |

Phoenix paths in this table are relative to src/appliance-core. UI and API files are classified by the layer they observe when that aids auditing. The implementing adapters remain on their own side of the interface.

## User repository

[mARScom-ask](https://github.com/Alex-Pennington/mARScom-ask) was added on 2026-12-29. A station user clones it to put Ask, the help window on the station screen, on his own station with his own Claude Code or Codex. The user installs it after the station itself. It is not part of the suite installer or of an appliance release pin, and it has no migration gate. Read the warnings at the top of its README first: the AI has full tools on the station.

## Release rule

Extract one boundary per change. First run the old and new paths on the same fixture and seed. Keep the existing target as a fallback through compatibility review. Record failures and skips alongside performance. Advance the index pin only after parity review. Revert the pin if the candidate changes delivery semantics or breaks a safety check.
