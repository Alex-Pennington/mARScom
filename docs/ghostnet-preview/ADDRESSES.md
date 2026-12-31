# GhostNet address data and the station book

**Candidate 11 · Internal reference · No contact or import exercise**

See the [upstream address file](https://github.com/s2underground/GhostNet/blob/7364b4155b5f881dd66803d5a5f05e644e5959b6/hfn-ale-net.csv) at the reviewed revision. Its slot is a position and its address identifies an entry. Neither supplies a channel, frequency, schedule, service choice, station identity or permission to call. This kit links to the source. It includes no upstream file, row, operational roster or codeplug.

## What belongs where

| Value | Owner | Preview rule |
| --- | --- | --- |
| Station call and service address | Station Setup | Use the invented test card only |
| Contact name and address | Address book | A contact points to a station. It cannot set the dial |
| Node address | Data link settings | Maintain it separately. Removing a contact does not remove the node |
| Channel label and tuning | Service plan and station controller | Keep the supplied plan. Do not derive channels from slots |

The preview supplies no direct GhostNet importer. Use the [PR1 test card](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/05-guide.md#test-card) for manual entry. Do not load a file for this trial.

## File and keyboard checks

[Station Setup](https://github.com/Alex-Pennington/mARScom-station/blob/f25da190e5c0b15fe6b62d602e18bcde226bed3a/scripts/guided_setup.py#L718-L785) checks file imports and keyboard edits differently. The [row validator](https://github.com/Alex-Pennington/mARScom-station/blob/f25da190e5c0b15fe6b62d602e18bcde226bed3a/scripts/station_values.py#L163-L188) checks one record at a time. Passing that check cannot establish a valid service address or delivery.

| Invented case | What code review or earlier testing supports |
| --- | --- |
| Name FAR, call TESTB | Ordinary station contact. Lowercase input is normalized for comparison |
| One character, a space in the call, or more than 12 characters | The station contact row validator rejects these |
| Two characters or digits only | The row can pass and later message validation can still refuse it. See [known limits](https://github.com/Alex-Pennington/mARScom/blob/pr1/docs/pr1/04-limits.md) |
| FAR and far in one file | File import refuses a repeated name. The replacement question belongs to keyboard entry |
| FAR and NEXT with one invented address | The earlier trial accepted both without a warning. Delivery was never tried |

In the [previous automated rehearsal](https://github.com/Alex-Pennington/mARScom/issues/137), the station read the short local format `name,kind,call,service` and the longer format `name,kind,call,ri,ale,members,note,service`. Neither format is the upstream list. File acceptance was observed on that build only. The C11 findings here are source review, with no new installation or live test.

## Attribution

The [upstream README](https://github.com/s2underground/GhostNet/blob/7364b4155b5f881dd66803d5a5f05e644e5959b6/README.md) identifies S2 Underground, S2A1 and CC BY-NC-SA 4.0. Keep the link and the material separate. Alex has not decided the licence for these papers. No endorsement is implied.
