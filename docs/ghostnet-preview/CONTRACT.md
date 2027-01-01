# GhostNet technical preview · Evaluator contract

**Candidate 12 · Internal draft · Distribution on hold**

The question for an evaluator is whether a new user can install a station, restart it, edit it, check a practice message locally and describe what still works after disconnecting the network. This independent project makes no claim of approval by GhostNet or S2 Underground.

## Scope and materials

- Start with a clean, spare x86-64 Linux Mint 22.3 computer, a browser window at least 1280 pixels wide, a keyboard, a local account with sudo access and a tested way to restore the computer. Keep all radio hardware disconnected.
- Read [requirements](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/03-support.md), [known limits](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/04-limits.md) and [installation and recovery](INSTALL.md). Installation downloads software, disables ModemManager and changes the time service. Keep the installation folder in place.
- Use only the fictitious [PR1 test card](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/05-guide.md#test-card), Local browser, ARS, encryption Off and No transmitter. Keep the real station in radio silence. The exercise uses a clean installation only.
- Prepare the [PR1 report](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/06-report.txt) and [extra rows](REPORT-ROWS.txt) together outside the test computer. Keep the same test ID. A hint counts as help. A reviewer must be able to reconstruct which step first differed without seeing personal data.

## What counts as success

Each guide step must agree with the running station before and after both restarts. Check the two exact versions and installed files at V1. Record the practice checks P1–P10 and disconnected checks D1–D4 separately, then record recovery at R1. Record each observation even when the setup reports success. Count an unaided completion only if the tester needed no hints.

**Stop immediately** for a radio connection, an unexpected send question, a lock warning or real radio silence off. Never release radio silence or approve a transmission. A waiting message with prior approval could otherwise leave the station. Stop also for a revision mismatch or a failed installation check. Preserve a short sanitized observation and mark later unattempted steps NOT RUN. Restore only from the prepared backup plan.

## Claims

| Topic | What the evidence supports | Limit |
| --- | --- | --- |
| Assembly and station tests | C12 passed the two-station run and exact first message after restart on dummy loads. See [proofs](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/02-proofs.md) | Those stations used prepared files. This says nothing about an independent installation or range |
| Installation | A program completed a [clean C12 installation](https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8272505860) on virtual Mint 22.3 without a radio. The final pair passed through step 5 after restart. The edit and second restart remain unverified on this build | The final clean no-radio guide has no human walkthrough. A slow computer may stop in the tests |
| Queue | C12 accepts all messages in one queue request or none | This concerns queue entry only. Never test sending. Stop on any live queue change |
| Help | The build includes 37 guide cards | No person has read the set. Corrections to EMCON, RESENDS and MSG-OUTBOX are outside the previously approved set |
| Local practice | The design checks a composition and refuses to queue it for the air | The automated [earlier rehearsal](https://github.com/Alex-Pennington/mARScom/issues/138) is historical. Repeat on C12 before claiming an observed result |
| Network disconnected | D1–D4 ask about the local screen, help, practice, restart and checks | Installation requires connectivity. No claim of offline installation, zero outside requests or long-term clock accuracy |
| Address data | [Address note](ADDRESSES.md) separates a contact from a channel | No native GhostNet import, working link or verified interoperability is claimed |
| Hardware | [PR1 support list](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/03-support.md) distinguishes bench devices from 34 untested models | No attached radio, Pi head, SDR, station monitor or Ubuntu qualification in this preview |
| Other applications | No shared-control test with JS8Call or FLRig | Coexistence remains unverified |
| USB image and first transmission | [Separate work](https://github.com/Alex-Pennington/mARScom/issues/59) | Both are outside this evaluation |

The [evidence register](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/07-evidence.md) separates tests from review. No operational traffic is appropriate. In synthetic tests the content check marked some incorrect text as verified. No receiver was observed doing this. The preview makes no delivery claim.

## Before distribution

A person must complete the walk on a spare physical computer. Alex decides the licence for the papers, the private reporting route and who will answer reports. These three decisions remain open. PR1 readiness and permission to circulate a particular preview are separate decisions.
