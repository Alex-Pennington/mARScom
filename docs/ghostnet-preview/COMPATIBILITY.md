# What do we know about ALE compatibility?

**Internal review · [#163][i163] · Candidate 12 · Records only**

## Proposed wording for [#164][i164] and [#140][i140]

Alex Pennington, author of PC-ALE 2.0, describes mARScom as an official addition to the PC-ALE family. Charles Brain created PC-ALE and Steve Hajducek continued its development. Alex reports receiving 2G ALE traffic on HFN. We have no recorded ALE test with another program that establishes interoperability. Ion2G reception, linking and message exchange remain unverified. The no-radio trial checks local practice only. No GhostNet approval is claimed.

## History and scope

- **Public history.** [HFLINK’s history][history] and [development credits][credits] cover the earlier PC-ALE work. The [later repository][author] credits Alex. The version 2.0 attribution and the relationship of mARScom to that family come from [Alex’s account][i163]. That issue also records his report of an endorsement. Keep that report attributed to Alex. It is separate from a statement by the other party, any network decision and all product tests.
- **Development method.** Alex’s description of a clean-room comparison applies only to the comparison with PC-ALE. It does not describe the receiver or the product as a whole. The radio-control sources illustrate how the team used a reference. The [driver notes][control] describe consulting command formats and writing separate code. [Station documentation][models] identifies the references. The [test source][test] compares model addresses and exercises simulated tuning. No versioned side-by-side ALE behavior log was located. Other comparisons are **to be confirmed by Alex**. The [receive path][origin] separately documents incorporated openALE code and a LinuxALE table.
- **Standard.** MIL-STD-188-141B (1 March 1999), Appendix A §§A.3.1, A.5.2.3, A.5.3, A.5.5.3 and A.5.7.2 distinguish words, soundings, one-to-one link establishment and automatic message display (AMD). A decoded word alone does not identify a complete sounding. A sounding can be heard without a two-way link. A link requires the completed exchange. Record actual text at the receiving application separately.

## Evidence by direction

The [C12 pins][pins] identify the software reviewed. **Unknown** means no matching result was found in these records. The [bench issue][i131] includes earlier candidates. The [C12 report][proof] supplies the later results. This review added no test.

| Question | Era, endpoints and direction | Recorded result and limit |
| --- | --- | --- |
| HFN reception | [Operator report][i163], build and date unspecified. Unknown HFN sender → mARScom | 2G traffic heard. Word count, complete sounding, sender software, link and delivered content unknown. Network membership cannot identify the program. |
| PC-ALE reference behavior | PC-ALE `8061faf3` and PAL `67ff773e` → [C12 station design][models] | Radio model and framing references only. No PC-ALE peer, paired receiver result or link trace established. |
| Address entry | [#134][i134], [earlier row check][syntax] and [C10 VM][vm] → local station book | Address form passed the row check. The VM read local formats. A repeated address under different names was accepted. The [C12 note][addr] distinguishes the upstream file, manual entry and later message checks. No native importer, delivery or repeat on C12 demonstrated. See [#137][i137]. |
| Ion2G reception here | Ion2G → mARScom, both versions unknown | Unknown even at word level. An [Ion2G-style frame comment][ion] describes a format, with no observation of an identified sender. |
| Ion2G reception there | mARScom → Ion2G, both versions unknown | Unknown. No peer-side receive record for a word or a complete sounding. |
| Call and answer | Either program as caller, versions unknown | No matched call, response and acknowledgement recorded for the pair. No persistent link demonstrated. |
| Message exchange | Each program → the other, versions unknown | No paired sent and received AMD text or application delivery record. A local practice refusal is expected and supplies no peer result. |
| Development bench | C12 `495d6b6b`, mARScom ↔ mARScom, dummy loads | [27/27 steps and exact first message after restart][proof]. The [ALE step][two] uses two project stations. Only one 3G bench mode is in scope, [fixed-channel RLSU][rlsu] with the [Appendix C endpoint][endpoint]. Earlier [BW0 detection limits][limits] are a separate measurement. No other implementation, general 3G conformance or on-air range follows. |

## Smallest remaining comparisons for operator review

1. First seek a sanitized existing record with both software versions, direction and the highest event actually observed. Ask whether the HFN observation distinguished a word from a full sounding. Keep unknowns where the record ends.
2. If separately approved, compare the same invented, known input offline in the named PC-ALE and mARScom builds. Score word decoding, complete sounding recognition and address presentation separately. Use the same approach for each Ion2G receive direction where offline playback exists.
3. Only a separately approved isolated two-program test could fill the remaining gaps if records are missing. Reverse roles once. Record each side’s call, answer, acknowledgement and link state, then whether one invented message arrived exactly in each direction. Record the build pair and outcome only. Keep identities, channels, captures and raw traffic private.

No external contact or test is requested here. An absent peer result limits the compatibility claim. It leaves the separate decision on local practice open.

[i131]: https://github.com/Alex-Pennington/mARScom/issues/131
[i134]: https://github.com/Alex-Pennington/mARScom/issues/134
[i137]: https://github.com/Alex-Pennington/mARScom/issues/137
[i140]: https://github.com/Alex-Pennington/mARScom/issues/140
[i163]: https://github.com/Alex-Pennington/mARScom/issues/163
[i164]: https://github.com/Alex-Pennington/mARScom/issues/164
[history]: https://hflink.com/pcale/
[credits]: https://hflink.com/HFIE2018/
[author]: https://github.com/Alex-Pennington/PC-ALE/blob/8061faf3d3f1476b502ca7cbab21c8480db348d8/README.md#L9-L11
[syntax]: https://github.com/Alex-Pennington/mARScom/issues/134#issuecomment-8249670340
[vm]: https://github.com/Alex-Pennington/mARScom/issues/137#issuecomment-8260258883
[addr]: https://github.com/Alex-Pennington/mARScom/blob/2ff2e09af54ffe2da2c2dcb4c7330223aa314f09/docs/ghostnet-preview/ADDRESSES.md#L5-L30
[proof]: https://github.com/Alex-Pennington/mARScom/blob/25b13a6ac1ef6befb945431414f622e91097f619/docs/pr1/02-proofs.md#L5-L22
[pins]: https://github.com/Alex-Pennington/mARScom/blob/495d6b6b2aac39693c8adc2c61086a4046cfc9fc/station-pins.txt#L1-L9
[limits]: https://github.com/Alex-Pennington/mARScom/blob/495d6b6b2aac39693c8adc2c61086a4046cfc9fc/ROADMAP.md#L197-L208
[control]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/tools/radio_drivers.py#L27-L31
[models]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/docs/radio-install.md#L87-L91
[test]: https://github.com/Alex-Pennington/mARScom-station/blob/9dcfd5e77c6b88cfd1ef71adda8b8f0317e7d920/tests/test_radio_drivers.py#L296-L305
[origin]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/third_party/openALE/README.md#L1-L13
[ion]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/third_party/openALE/include/Word/ale_sequence.h#L173-L201
[rlsu]: https://github.com/Alex-Pennington/mARScom-harness/blob/1f54b55a937c9547e30b9d3df825afe28e219af6/tools/rlsu_leg.py#L3-L5
[endpoint]: https://github.com/Alex-Pennington/mARScom-link/blob/91a129c757206a1df098b42a88dec5fc36feeb6c/tools/ale_rlsu.py#L1-L3
[two]: https://github.com/Alex-Pennington/mARScom-harness/blob/1f54b55a937c9547e30b9d3df825afe28e219af6/tools/ale_leg.py#L3-L5
