# Design of the service modules

Roadmap step 2, item 8. This document is a design. It changes no program.

**Words in this document.** The *program* is the appliance core that we distribute. A *module* is an add-on for one
service. It has two optional parts: the *form part* (message form and digest) and the *cipher part*. The *ACP forms* are
the message forms that the program builds from the ACP standards. A *deviation* is a difference from the ACP standard as
written.

## 0. The rules that this design obeys

1. The program, with its own PN cipher module, follows the ACP standards as written.
2. A module reads a message and gives its kind, its fields and the digest result. It also writes a message from the
   fields.
3. The service file names the module. An agency adds its own module. A private module does not go into these repos.
4. All deviations from MSC or from MARS practice move into the module of the MARS service. The MARS messages on the air
   stay the same, byte for byte.
5. A service with no module sends the ACP form only. The amateur service (ARS) has its own module, with its message
   adapter and its encryption (Alex, 2026-12-27; section 3.3).
6. Encryption is in the service file. The setup tool sets it. SETTINGS does not show it.
7. The software filters no message text without a cited ACP section.

## 1. Today

### 1.1 Summary

The first half of the separation is done. An interface (`msgform::Rules`) separates the ACP code from the MARS code, and
the default rules follow ACP 127(G) and ACP 126(C). But the program has one set of rules for all services:
`rules_for(service)` ignores the service and returns the MARS rules. **Today each service, also ARS, sends the MARS
form.** The interface is C++ and compiled into the program. An agency cannot add a form module. Only the cipher can be
loaded.

### 1.2 Where each decision is made

All paths are in mARScom-apps under `appliance/`, if no other repo is given.

| Decision | File and function |
|---|---|
| Which rules a service uses | `src/msg_form.cpp` `rules_for` (ignores the service); `built_in_rules` in `modules/mars/rules.cpp` |
| The rule interface and the ACP defaults | `src/msg_form.h`; `src/acp127.h` `ReadRules`, `WriteRules`; `src/acp126.h` `WriteRules` |
| Write ACP 127 and ACP 126 | `src/acp127.cpp` `build_sections`; `src/acp126.cpp` `build_sections` |
| Write the forms that a template gives | `src/compose.cpp` `check`, `catalog`, `acp_procedures`; `modules/mars/compose.cpp` `describe`, `envelope`, `write` (the 16L forms) |
| Message texts (templates) | `src/compose.cpp` (all templates, also those that come from MARS samples) |
| Read a received message | `src/received.cpp` `parse`; `src/msg_form.cpp` `Rules::read` (ACP); `modules/mars/read.cpp` `Rules::read` (MARS) |
| Read our own ACP 127 message | `src/acp127.cpp` `parse` |
| Digest: compute, check, add | `src/digest.cpp`; `modules/mars/digest.cpp` `digest_of`, `digest`, `seal` |
| Repeat request after a bad digest | `modules/mars/rules.cpp` `repeat_request`; `src/api_server.cpp` `parse_traffic` |
| Signature line | `src/station.cpp` `sign`, `check_signature`; `src/api_server.cpp` `compose_send` |
| Chat lines | `src/acp201.cpp`; `src/core.cpp.in` `cut_loose`, `plain_chat`, `plain_unit` |
| Automatic receipt | `src/api_inbox.cpp` (the QSL call) |
| Net call-up | `src/api_ops.cpp.in` `net_callup`, `callup_text` |
| Codress layout | `src/codress.cpp` `encipher_sections`, `decipher`, `indicator_of`; rules `codress_line5`, `key_indicator` |
| Cipher: which one | `src/main.cpp` (`cipher::load_installed` at start); `src/api_server.cpp` handout import and `cipher` calls |
| Cipher: load and check | `src/cipher_slot.cpp`, `src/cipher_check.cpp`, `sdk/pna_cipher.h` |
| Built-in cipher | `modules/pna_aes.cpp` |
| Encryption on or off | mARScom-network `src/services.cpp` (column `messages.encryption`); `src/compose.cpp` `format_refusal`; mARScom-network `host/admission.inc` |
| Read the service file | mARScom-network `src/services.cpp` `parse_service_table`; mARScom-station `tools/services.py` |

The web screen gets the forms and their fields from the core. It holds no message form of its own.

One cipher slot serves all services of a station. The service file does not name the cipher.

### 1.3 Deviations that the code has now

`appliance/README.md` in mARScom-apps has the full tables of differences. The list below adds what those tables do not
have (items 26, 27 and F1).

**How this list was checked.** The code locations were read in `origin/main`. These paragraphs were read in the
publications: ACP 127(G) 131, 134, 138, 151, 201, 202, 203, 204, 205, 405; ACP 126(C) 104, 202.x(2), 301, 302, 401,
403, 409; ACP 201(A) 313 to 317. The other paragraph numbers come from the README tables and were not read again for
this design.

**Deviations from MSC or MARS practice.** Today all services send them. All move into the MARS module. "Source" shows why
we have the deviation. Only the MARS service needs these deviations. No other service needs one. "Kept" means that no MARS source shows that the deviation is necessary. The module keeps it so
that no byte changes.

| No. | What the program sends | ACP section | Source |
|---|---|---|---|
| 1 | A `[DIGEST:...]` line before `NNNN` | ACP 127 format lines 14 to 16; ACP 126 112 | MSC |
| 2 | `VZCZC` with no channel letters | ACP 127 131, 202.a | MARS, MSC |
| 3 | No five spaces on line 1 where there is no prosign, and on 16L | ACP 127 138.a | MSC; kept |
| 4 | The 16L form: format lines 2 and 3 on one line | ACP 127 143, 145.b | MARS, MSC |
| 5 | 16L has no format line 5; 16L SIMPLE has no precedence | ACP 127 151.a | MARS, MSC |
| 6 | 16L has no security warning | ACP 127 124, 203.b | MARS, MSC |
| 7 | 16L does not check the characters; lower case goes as typed | ACP 127 134.b, 140 | MARS, MSC |
| 8 | Station serial `#0001` on format line 3 | ACP 127 115, 129, 140 | MARS, MSC |
| 9 | `#` in the text of a service message and a repeat request | ACP 127 134.b, 140 | MARS, MSC |
| 10 | The service message template only in 16L | ACP 127 405.a, 405.c | MSC |
| 11 | `ZNY EEEEE` with `UNCLAS FOUO` | ACP 127 124.b, 203.a | MARS |
| 12 | Codress key indicator after the date-time group | No publication places it; ACP 127 format line 5 has none | MARS |
| 13 | Call signs and tactical calls as ACP 127 routing indicators | ACP 127 204.a | MARS |
| 14 | Lines longer than 69 characters | ACP 127 138.f; ACP 126 104.f, 403.a | MARS, MSC |
| 15 | A routing indicator can occur two times | ACP 127 204.c | Kept |
| 16 | Plain language with call signs in one address part | ACP 127 205.a | Kept |
| 17 | Extra spaces and empty lines are removed | ACP 127 201.b, 138.e, 210.a; ACP 126 401.a | Kept |
| 18 | No pages | ACP 127 208.a to 208.d; ACP 126 409 | Kept |
| 19 | No transmission sections | ACP 127 208.e to 208.g; ACP 126 410 | Kept |
| 20 | No five spaces before an ACP 126 transmission | ACP 126 104.a | MARS |
| 21 | No time group before the call | ACP 126 302 | MARS |
| 22 | An ACP 127 `VZCZC` line on an ACP 126 message | ACP 126 112, line 1 | MARS |
| 23 | `UNCLAS` omitted on a net call-up | ACP 126 112 line 12, 404 | MARS |
| 24 | One `NR` for all called stations | ACP 126 202.x(2) | Kept |
| 25 | An address as `RI/PLAIN` in ACP 126 | ACP 126 112, lines 6 and 7 | MARS |
| 26 | Chat in the `chat\|ID\|` form, and `ack\|`, `nack\|`, `canx\|` replies, to a station with the link format `plain` | ACP 201(A) 313 to 316 | MSC |
| 27 | The automatic receipt line `QSL _R_...` | ACP 201(A) 317 | MSC |

The MARS reader also accepts many differences in received traffic. It moves with the module. The stream reader that finds
the `chat|` and `ack|` forms is in the program (`core.cpp.in` `cut_loose`) and moves too.

**Template texts.** Some templates come from MARS traffic samples (status strip, AMARS monthly report, net reports,
general administration forms with `MSGID` and `SUBJ` lines). No ACP publication defines these texts. They are MARS
message forms, but they are in the program.

**Differences that do not come from MSC or MARS.**

| No. | What | ACP section | Where |
|---|---|---|---|
| N1 | A `[SIG:...]` line, longer than 69 characters, on a signed message | ACP 127 format lines 14 to 16, 138.f; ACP 126 112 | Program, all services (decision 2) |
| N2 | No letters-shift or figures-shift functions, no 12 LTRS after `NNNN`, no bell | ACP 127 137.e, 138.d, 138.g, 151.b; ACP 126 104.d | The text is ASCII. No ASCII form is on file. Stays |
| N3 | `UNCLAS EFTO` goes with no added encryption | US SUPP-1(K), addition to ACP 127 203.a | Operator's marking. Stays. The program does not filter it |
| N4 | Routing indicators of one relay station are not grouped | ACP 127 204.b | The program has no relay station data. Stays |

**One fault in the ACP rules.**

| No. | Fault | ACP section |
|---|---|---|
| F1 | The ACP rules accept only letters for a station in ACP 126. A call sign with a digit is refused, both on writing and on reading. ACP 126 permits call signs | ACP 126 301.a |

F1 must be repaired before ARS can use the ACP forms. The golden files of the ACP rules use letters only, so no test shows it.

## 2. The module contract

### 2.1 The module folder

```
/usr/local/lib/greybeard-ale/modules/<name>/
  module.json    name, version, title, the parts, the SHA-256 of each file
  form.so        the form part (optional)
  cipher.so      the cipher part (optional)
  lib/           libraries that the parts need (optional)
```

- `<name>` is 1 to 32 characters of a-z, 0-9 and `-`. The name `pna-aes` is reserved.
- Root owns the folder and all files. No other user can write them. The program refuses a folder that is not so. A
  developer test stand can use `--services-unlocked`, as for service files.
- At least one part must be present.

### 2.2 The service file

One new column in `messages`:

```json
"messages": { "encryption": false, "module": null }
"messages": { "encryption": true,  "module": "mars" }
```

- `null` means: the ACP forms, and the built-in cipher `pna-aes` if encryption is on.
- A name means: the parts in that module folder.
- A module with no cipher part uses `pna-aes`. A module with no form part uses the ACP forms.
- A module with a cipher part is the only cipher of that service. The program never uses `pna-aes` in its place.
- `messages.encryption` stays the only switch. With `false`, the program does not load the cipher part.
- The column is required at the end of the work (section 6). A file without it is then refused. This prevents that an old
  MARS file silently gives the ACP form.
- The list `messages.formats` can name the forms of the module.

No program holds the name of a service. The program sees only the column.

### 2.3 The calls of the form part

The form part is a shared library with a C interface (`sdk/pna_form.h`). It has one table with the interface number
`PNA_FORM_ABI` (1), the name, the version, and one function:

```c
int (*call)(const char* op, const unsigned char* in, size_t in_len,
            unsigned char* out, size_t* out_len, char* err, size_t err_cap);
```

`in` and `out` are JSON in UTF-8. Message bytes are in base64, so a form need not be text. The buffer rules are those of
`pna_cipher.h`: the program owns all buffers.

| `op` | Input | Output |
|---|---|---|
| `describe` | the service file values that concern identity | the procedures and templates, their fields, hints, markings, default procedure, and whether the form accepts a signature line |
| `check` | template, procedure, field values, station call | the problems: field, severity, text, proposed value |
| `write` | template, procedure, fields, station call, originator prefix, channel letters, time, serial numbers | the message parts as bytes, with the digest; the names and limits of the serial counters |
| `read` | the bytes of one message | kind, procedure, fields, digest state (absent, not readable, not compared, wrong, correct) and value, warnings |
| `split` | bytes of a received stream, and a flag "no more will come" | the complete messages, and the number of bytes used |
| `answer` | type (receipt, chat reply, repeat request) and the fields of the received message | the bytes to send, or "none" |
| `codress` | a built message and the cipher groups, or a received message | the message with the groups in place; or the key indicator, date-time group and groups |

`describe`, `check`, `write`, `read` are required. A module can refuse the others with `NONE`. Then the program uses
nothing in their place: no automatic answer, no codress.

**Results.** `OK`, `SHORT` (buffer too small), `NONE` (not supported), `NOT_MINE` (`read` does not know this message),
`REFUSED` (the input breaks the form), `FAILED`. Each result but `OK` gives a reason in plain words in `err`.

**The program keeps control.** The program draws the serial numbers. It takes the radio destination from the field that
the operator filled, not from the module's bytes. It decides if an answer is permitted and sends it. A module gets no
key for a signature. The signature line, where permitted, is added by the program.

### 2.4 The calls of the cipher part

The cipher part is today's cipher module (`sdk/pna_cipher.h`, interface 1) with no change: `load_key`, `key_check`,
`encrypt`, `decrypt`. The checks of `cipher_check` apply to it. Keys stay in the key tape and keyring of the program.
An agency that has its keys in another file format converts them to a key tape outside the program.

### 2.5 Versions

- An interface number (`PNA_FORM_ABI`, `PNA_CIPHER_ABI`) changes only when an old module cannot operate. The program
  refuses another number and gives the two numbers in the message.
- A new `op` needs no new number. An old module answers `NONE`.
- The module version is a text for people and for the record.
- JSON keys that a reader does not know are ignored.

### 2.6 How a module is found, loaded and isolated

1. At start, the program reads the service files. For each named module it looks only in the folder of section 2.1.
2. It examines the owner, the write permissions and the SHA-256 of each file against `module.json`.
3. It starts one helper process (`pna-module-host`) for each part of each module.
4. The helper limits itself **before** it loads the library:
   - no new privileges; limits on memory, processor time and open files; only the pipes to the program stay open;
   - a system call filter that refuses sockets, program execution and control of other processes;
   - a file access limit (Landlock): read of the module folder and the system libraries only; no write at all.
5. If the computer cannot set a limit, the helper does not load the module.
6. The program and the helper talk through pipes. The program waits a fixed time for each call. A helper that stops or
   is too slow is ended and started again one time. A second failure makes the module "failed" until the next start.

A library that is loaded in the program itself can do all that the program can do. The helper is what enforces the rules
of section 2.9. The cipher part gets the key only for the call, in its own process.

### 2.7 If a module is missing, wrong or fails

| Case | What the program does in that service |
|---|---|
| Folder missing; bad owner; wrong SHA-256; wrong interface number; limit cannot be set | No composed message goes out: no form, no chat, no plain text, no automatic answer. The screen gives the reason |
| Form part fails during a call | The one send or read fails. The screen gives the reason. After a second failure, as above |
| Cipher part missing or failed | Codress is off. Plain forms go out if the form part is good |
| `write` gives no bytes, too many bytes, or bytes that `read` does not give back with the same procedure and a correct digest | The message does not go out |

In all cases:

- The station stays usable. Other services operate as before. Reception, records, the radio control and the screens
  operate.
- Received traffic is stored. The program shows it as text and marks it "not read".
- The program never uses the ACP forms or another module in place of a named module.

### 2.8 The record keeps the original bytes

- The store keeps the bytes of each message as they were sent or received. Nothing rewrites them.
- Today the plain text path replaces bytes that are not printable before it stores them (`core.cpp.in` `plain_unit`). A
  new column keeps the original bytes when they differ.
- Each record also keeps the module name, version and SHA-256 that wrote or read it.
- Kind, fields and digest result are derived data. The program can read the original bytes again with a newer module.

### 2.9 What a module part may never do

| Never | How this is enforced |
|---|---|
| Key a radio | No socket and no access to `/dev` or to the key services |
| Open a network connection | No socket |
| Write a file | No write access, also not in its own folder. A part keeps no state |
| Start a program or control another process | System call filter |
| Read station keys, records or other modules | File access limit |

Tests give a bad module to the helper: each of these actions must fail, and the program must continue.

## 3. The MARS module

### 3.1 What moves into it

The module `mars` is open source. It is in mARScom-apps, `appliance/modules/mars/`, and installs as
`modules/mars/form.so`. It has no cipher part. It links the same ACP code as the program, and adds the MARS rules.

It takes:

- deviations 1 to 27 of section 1.3;
- the 16L procedures and their checks;
- the MARS reader and the `[DIGEST:]` check;
- the `chat|`, `ack|`, `nack|`, `canx|` forms, the stream split for them, and the link format `plain`;
- the automatic receipt line and the repeat request text;
- the message templates that come from MARS samples (decision 4);
- the MARS practice samples of the training mode;
- the `fl3` request value and the `mars_fl3` fields.

The program keeps the ACP forms, the ACP readers, the free text and service message templates, pages and sections, and
the rule hooks that have no service name.

### 3.2 The test: MARS messages stay byte for byte the same

1. **Before any code moves**, make golden messages with the program of today. Use a fixed clock, fixed serial numbers,
   invented call signs and routing indicators, and the fixed test cipher modules.
2. Cover: each pair of template and procedure; each marking; long texts, long lines, empty lines and runs of spaces;
   repeated routing indicators; multiple calls; net call-up; codress; each chat kind, the `chat|` form and its replies;
   the receipt line; the repeat request; a signed message.
3. Read side: store the result of `read` (kind, fields, digest state, warnings) for each golden message and for the
   samples that are in the repo now.
4. After each step, the same inputs must give the same bytes and the same read results. The test compares the files. A
   difference stops the change.
5. In step 8 the test runs through the installed module and the helper process. It gives the same golden files.
6. A change of a golden file is a change on the air. It needs a decision of Alex.

The ten golden files that exist today stay without change.

### 3.3 The ARS module

Alex, 2026-12-27: ARS has an adapter, and it goes in with the encryption module. Build it in candidate 5.

- The module `ars` is one folder (section 2.1). It has a form part, the *adapter*, and a cipher part. It uses the same
  contract as each other module. The program gets no special case for ARS.
- The form part holds what ARS uses and the ACP documents do not permit as written. The first example is an amateur call
  sign in the routing line of ACP 127: ACP 127(G) 204.a permits only routing indicators from ACP 117. ACP 126(C) 301.a
  permits call signs.
- Files and encrypted messages: the program builds them only in the ACP 127 form today. The adapter must supply a form
  for them, so that ARS does not lose them.
- The cipher part goes through `sdk/pna_cipher.h`, as each cipher does. `messages.encryption` in the service file stays
  the only switch. The shipped amateur table has it off.
- Before the first code change, make golden messages of ARS with the program of that day, as in section 3.2.
- **Open:** the full list of the forms that go into the adapter. Alex sees the list before step 7.

## 4. The services with no module: ACP only

A service with `"module": null` sends the ACP forms only.

Tests:

1. Run with **no module installed**. Compose each template in each procedure that the service shows. Compare with golden
   files of the ACP forms (`tests/golden-acp/`, extended).
2. Examine every output for MARS marks: `[DIGEST:`, a `#` serial, `UNCLAS FOUO`, `VZCZC` without channel letters,
   `chat|`, `QSL _`, a 16L procedure. One mark fails the test.
3. Drive each send call of the API, with automatic answers, and examine the bytes on the simulated link.
4. Install the MARS module beside it. The output of the ACP service must not change. The module must get no call.
5. Each row of section 1.3 has one case that shows the ACP behaviour. Add a case for F1: a call sign with a digit.
6. The test `test_no_service_names` stays.

The test tables of AMARS and AFMARS name the module `mars`. The test table of ARS and the shipped amateur table name the
module `ars`. A test table with `null` stays, for the ACP forms.

## 5. The setup tool

For each service, the setup tool:

1. Reads the module name from the station values. It looks for the module in the folders that the person gives. It never
   gets a module from the network.
2. Shows from `module.json` and `describe`: name, title, version, the parts, the SHA-256 of each file, the message forms,
   whether the form has a digest, and for a cipher part its name and key size.
3. Says: "This module is a program that reads and writes your messages. Install it only if you trust its source." The
   person confirms with Y.
4. Copies the folder, with root as owner.
5. Does the checks: the loader checks, a write-and-read test of each form, and `pna-cipher-check` for a cipher part. A
   failure removes the copy and says what to do. It cannot permit transmission.
6. Asks about encryption. It explains the effect and the responsibility of the operator. It names no law. The person
   confirms with Y. It writes `messages.encryption` and `messages.module`.
7. Uses the same checks as the install script (#65). There is no second set of checks.

In version 1 a module asks no questions of its own.

## 6. The work, in small steps

Each step is one set of pull requests that keeps T0 and T1 passing. Pins move together where two repos change.

| Step | Work | Repos | Risk |
|---|---|---|---|
| 1 | Record the MARS golden messages and read results (3.2). No program change | apps | Low. The gap is a form that no case covers |
| 2 | Repair F1. Add the ACP golden cases for call signs | apps | Low. MARS output does not change |
| 3 | Keep the original bytes and the writer identity in the record | apps, network | Medium: store upgrade. Copy the store before the upgrade |
| 4 | Move the MARS and MSC parts that are still in the program behind the interface: chat forms, receipt, stream split, link format, templates, `fl3`, training samples. Add the interface calls that are needed | apps, contracts, network | Medium. Golden files prove no change |
| 5 | Add the optional column `messages.module` to both loaders. The install script adds `"module": "ars"` to the amateur table that it installed. It changes no other table. It tells the operator to set the name in each other table | network, station | Low. Loaders first, tables second |
| 6 | Select the rules per service. All call sites get the service. `"mars"` gives the MARS rules; `null` gives ACP; no column still gives MARS | apps, network | Medium to high: many call sites. A message with no service is read but never answered |
| 7 | Make the column required. Amateur table: `ars`. **Alex sees the list of the ARS forms before this step.** Update the walks, the guide pages and the station tests | apps, network, station, web, audit, harness | High. Needs decisions 1 to 5. Both stations of a test pair get the same version |
| 8 | Add `sdk/pna_form.h`, the module folder, `pna-module-host` and its limits, and `pna-form-check`. Build the MARS rules as `form.so`. Remove them from the program | apps, contracts, station | High: new process and packaging. Golden files prove no change |
| 9 | Move the cipher to the same loader, one cipher per service. Existing installed cipher modules move to the new folder | apps, station | High: encryption. A failed move leaves codress off, not changed |
| 10 | The setup tool part of section 5 (with roadmap item 9) | station | Medium |
| 11 | Update `docs/`, the module author guide, and the appliance README tables | apps | Low |

Steps 1 to 4 need no decision and change nothing on the air.

## 7. What the coordinator decided (2026-12-27)

These follow from the rulings of Alex. Change them if one is wrong.

- **No helper process in the first version.** The form part is loaded as the cipher module is loaded today: only from the
  folder that root owns, and only after the checks of section 2.6 items 1 and 2. Section 2.6 items 3 to 6 and the
  enforcement in section 2.9 come later, if modules from other people are offered. Until then, section 2.9 is a rule
  for the author of a module, and the program does not enforce it. Step 8 becomes smaller: no `pna-module-host`.
- **Items 2 to 5 below: as recommended.** The ruling is that all other services send the ACP form only. "Plain text" has
  no form, so it stays.
- **Item 6 below: as recommended.** The setup tool installs the module that the service file names.
- **Item 1 below: decided by Alex, 2026-12-27.** ARS gets its own module (section 3.3). Candidate 5 builds it. Items 3
  and 4 below then belong to the ARS adapter. Steps 1 to 6 do not depend on them.

## 8. The items for Alex

These change what an operator sees or what goes on the air.

1. **ARS loses ACP 127.** *Replaced on 2026-12-27 by the ARS module, section 3.3. The text below is the state before.*
   ACP 127 permits only routing indicators (204.a). An amateur call sign is not one. With the ACP
   rules ARS gets ACP 126, chat and plain text. It gets no 16L and no ACP 127. The program has codress and file transfer only in ACP 127, so ARS also cannot send a file, and ARS with encryption on has no encrypted form until ACP 126 codress (406) is built. This also ends the use of your
   ruling of 2026-11-29 (bare `VZCZC` in ARS), because ACP 126 needs no `VZCZC` line.
   *Recommendation: accept, and add ACP 126 codress as a later step.*
2. **Signature line.** `[SIG:...]` is from this project, not from ACP. *Recommendation: a service with no module sends no
   signature line. The MARS module keeps it, so MARS bytes do not change.*
3. **The QSL key in ARS.** Today it sends the MSC receipt line. *Recommendation: send an ACP 201(A) chat line with `R`
   (317).*
4. **Templates in ARS.** Today ARS shows the templates that come from MARS samples. *Recommendation: move all of them into
   the MARS module. ARS keeps free text, service message and plain text.*
5. **Plain text in ARS.** The form "Plain text" is the operator's text with no ACP envelope. *Recommendation: keep it.*
6. **Cipher module from a handout.** Today a signed handout can install a cipher module while the station operates. A
   module that root owns cannot be installed this way. *Recommendation: only the setup tool installs modules. A handout
   gives key tapes, and names the module that it needs.*

## 8. Small matters, already decided in this design

- One new column `messages.module`, required at the end. `null` is the ACP form.
- A module is a folder of shared libraries with a C interface. The ACP forms are not a module.
- Each part runs in its own limited process. No write access at all.
- A missing or failed module stops all composed sends of that service, also chat and plain text.
- The service file holds the name of the module, not a hash. Root ownership gives the trust. The record holds the hash.
- A module has no questions of its own and no key format of its own in version 1.
- Old messages that only the MARS reader can read show as text in a service with no module.

**Not part of this work:** the frequency card import, the sealed plan of a bundle, and the `EXERCISE` lines of a net
call-up. They are not a message form, a digest or a cipher.
