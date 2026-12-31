# GhostNet address data and the mARScom address book

**Draft for review · 31 December 2026 · Internal · [mARScom#134](https://github.com/Alex-Pennington/mARScom/issues/134)**

Reading only. This page says what the public GhostNet address file is, where such an address can go in a mARScom
station by hand, and what the file does not give. It has no frequency, no real address and no real station list. All
examples are invented and do not work on the air.

## What was read

| Source | Revision |
| --- | --- |
| [s2underground/GhostNet](https://github.com/s2underground/GhostNet), file `hfn-ale-net.csv` | `7364b4155b5f881dd66803d5a5f05e644e5959b6`, 2026-05-13 |
| mARScom-station, `scripts/station_values.py`, `scripts/guided_setup.py`, `plans/services/amateur.json`, `plans/channels/amateur.json` | `2886adfae386644e652febaeff495ee874e6d628`, the installer of PR1 |

## What the upstream file is

Two columns, `Slot Number` and `Address`, and 10 rows. Both columns are **address data**: a place in a list, and the
ALE address in that place. The slot numbers are whole numbers of 1 or 2 digits. The addresses have 4 to 8 characters,
capital letters and digits. Each slot and each address is in the file one time.

The file has no channel, no frequency, no mode, no service, no key, no permission to call a station and no name of a
person. Nothing of that can be taken from it, and this page takes nothing of that from it.

## Three things that are not the same

| In a mARScom station | Where it is | What the upstream file gives for it |
| --- | --- | --- |
| The identity of your station: the station call and your address in the service | Station Setup, values of your station | Nothing. Your address is yours; the file does not give you one |
| A contact: a name and an address of another station, in a service | The address book (`book.csv`: name, kind, call, ri, ale, members, note, service) | An address. You give the name and the service yourself |
| A channel: a label, a mode and a dial setting | The channel plan of the service. The station controller owns it | Nothing |

A slot number has no field of its own in the address book. A person can put it into the name or the note of a
contact. The station does not use it.

## Entry by hand: what the check does

There is no importer for this file, and none is promised. The way that exists is the address book of Station Setup:
one contact at a time, or a file in the form of `book.csv`.

The rows below were run through the row check of the pinned Station code (`book_row`), service ARS. That is the
check of the setup, not a run of the station. Nothing was installed.

| Invented entry | Example | Result of the row check |
| --- | --- | --- |
| Valid: letters and a digit, 6 characters | `TEST1A` | Accepted |
| Valid: 8 letters | `TESTWEST` | Accepted |
| Valid: with a hyphen | `TEST-1A` | Accepted by the book. It is not in the form of an ARS address (letters and digits only), so it can have no node address |
| Lower case | `test1a` | Accepted: the check reads it as capitals |
| 2 characters | `T1` | Accepted by the check. Known fault: a message to it is refused later ([mARScom-apps#59](https://github.com/Alex-Pennington/mARScom-apps/issues/59)) |
| Digits only | `12345` | Accepted by the check. The same known fault |
| Malformed: 1 character | `T` | Refused: "call has 2 to 12 letters, digits or '-'" |
| Malformed: 13 characters or more | `TESTSTATION13` | Refused, the same text |
| Malformed: a space or `/` | `TEST 1A`, `TEST1A/P` | Refused, the same text |
| Unsupported: `@` or `?` in the address | `@?@` | Refused as an address. Such signs can go only in the `ale` column |
| No address, a name only | name `FAR` | Accepted: the name is then the address |
| Duplicate: one name in two rows | `FAR` and `far` | The row check accepts each row. Station Setup has its own check, which reads both as one name: the code refuses such a file, and asks "Replace it with new values?" at the keyboard. **Not tested on an installed station** |
| Duplicate: one address under two names | `FAR` and `NEXT`, both `TEST1A` | The row check accepts both. **What the station does with it: not tested** |

**The form of the upstream addresses.** All 10 addresses of the upstream file at the recorded commit have a form that
the row check accepts as the address of a contact, and that the ARS address pattern accepts. This is a statement
about their form only. It does not say that a station answers, that a link works, or that a call to one of them is
permitted.

## The boundary

- An address in the book is a place to send to. It is not a channel and not a schedule.
- The preview has no transmitter and keeps radio silence on. No result of the preview is a result about a GhostNet
  station or a GhostNet net.
- The channel plan that comes with the station is the project's own. This page does not compare it with any net.
- A wish for an importer, or for a slot field, is a feature request. It stays out of the frozen preview.

## Attribution and what must not go into the kit

The upstream README says: "S2 Underground © 2025 by S2A1 is licensed under CC BY-NC-SA 4.0". The repository has no
separate licence file at the recorded commit. So:

- Link to the upstream file. Do not copy it, or any row of it, into the kit.
- No real roster, no codeplug, no frequency, no private configuration and no logo or name of a third party as if
  the project had its support.
- If a later paper must quote upstream text, it needs the attribution, the licence name, and a check that the use is
  non-commercial and shared alike. Alex decides that.

## Gaps

- No station ran. The results above are the setup's row check only.
- **A duplicate name or a duplicate address in the address book file is not tested.** The code refuses the
  duplicate name; for the duplicate address no rule was found in the row check. Both need a run on a disposable
  installation
  ([mARScom#137](https://github.com/Alex-Pennington/mARScom/issues/137)).
- The `ale` column of the address book was not examined further.
