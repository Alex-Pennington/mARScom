# Handoff: the off-line decode work only

From `tyr-lead-ale-public-orchestrator-1224-0227`. That session keeps the 99-hour test and stays up.
You take the off-line decode questions and nothing else.

## 1. Task as launched

The predecessor was launched for mARScom-modem#2 (MIL-STD-188-110 conformance). The off-line work came
later, as questions from the session `tyr-nodemap-marscom-contracts-orchestrator-1224-0952`, which writes
the off-line decoder contract. Alex sent that session to ask.

Alex then said, 2026-12-24, about the predecessor's questions to him:

> "Okay, so this reeks of you not understanding how the program that you're working on works. Okay, every
> agent involved in this has to understand if they're gonna be of any help at all."

> "You stay focused on the tests that you're running. And actually, you could hand this off. / hanoff only
> the offline work"

**So your first job is to understand the program by reading the code. Build nothing, and ask him nothing,
until you can explain one decode from start to end.**

## 2. Done and merged

Nothing for the off-line decode. The predecessor changed no off-line code.

## 3. Open, and where

The contract is `offline/recording-decode.md` in mARScom-contracts. The contracts session owns it.

These six questions from that session have no answer yet:

1. Which program does a person or a service start with a recording? Repo, commit, command line.
2. What does that program do itself, and which modem programs does it start, with which options?
3. Where does `ale-rx` come from?
4. What did the old "big brain" decode do? Is that the path Alex means?
5. What must the service run, so that it uses only the off-line modem and `ale-rx`?
6. The compute server's worker calls `m110d_rx --stream`. Is that correct, and is it allowed?

### What the code says

Read on 2026-12-24, by reading only. Nothing was run. Check each line yourself.
Commits: mARScom-station `3a54d0f`, mARScom-modem `de37fd2`, mARScom-link `1d8ad13`, greybeard-ale `087c7765`.

- **Start.** A timer starts `gale-recorded-decode@STORE.service`, which runs `run.sh`
  (mARScom-station `examples/deploy/compute/`). The worker is `tools/recorded_decode.py`. Its options are
  `--recordings --scratch --bin-dir --modem-commit --cpus --store-index` (lines 188-196).
  `run.sh` itself was not read.
- **Which recordings.** `RADIODIR/rec/DAY/NAME.flac` with a sidecar `NAME.json` that has `closed: true` and
  `decode_pending` equal to the SHA-256 of the file (lines 124-144, 263-272).
- **The decode.** The worker imports `tools/gale_rx.py` as a library and calls `_decode` (lines 23, 41-43).
  `gale_rx.py` makes 8 kHz mono audio, starts the decoders, reads their output, and writes the results
  (`decode_audio`, line 9081; `_start_passes`, 9398; `_decode_all`, 9454). **This existing program already
  joins the sidecar, the audio and the modem programs.**
- **Programs it starts:**

| Program | How it is called | Where |
|---|---|---|
| `ale-rx` | two times: normal, and `--soft` | `gale_rx.py:9403-9408` |
| `m110d_rx` | `--stream --phase-retry --max-message 610`, with the closed file on stdin | `gale_rx.py:9409-9412`, `9791-9795` |
| `appc_rx` | `--out-dir DIR FILE`; a long recording goes in pieces | `gale_rx.py:9413-9417`, `9642-9646` |
| `m110a_rx` | first to find preambles, then on a cut for each message, at several frequency offsets | `gale_rx.py:9465-9515`; the call is mARScom-modem `tools/m110a_check.py:82-95` |

- **`ale-rx`** is built in mARScom-link: `CMakeLists.txt:24`, source `src/ale_rx.cpp`. The older copy is in
  greybeard-ale `CMakeLists.txt:19`.
- **`m110d_rx` without `--stream` decodes one transmission in a file** (mARScom-modem
  `third_party/m110-modem/m110d_rx/main.cpp:1,165-183`). With `--stream` it reports every transmission. The
  off-line worker uses `--stream` on closed files, in greybeard-ale `087c7765` (`gale_rx.py:8836`) and in
  mARScom-station main.
- **Two things have been called "big brain":** the compute server's worker for station recordings, and the
  newer `tools/bigbrain.py` with `verification/bigbrain_queue.py`. Alex cancelled the newer one
  (greybeard-pi-cluster `ENGINEERING_LOG.md`, 2026-12-24). Both use the same functions in `gale_rx.py`.
- **Length limit.** The worker cuts a 110A message at 300 s (`m110a-max-message-s`, `gale_rx.py:249`), and
  `m110d_rx` gets 610 s. The recordings of the 99-hour test hold one unbroken hour each, as WAV and I/Q with
  different sidecars. So this worker, as it is, cannot decode them whole.

### Errors of the predecessor. Do not repeat them

- It told Alex and the contracts session that `--stream` belongs only to the real-time modem. That is wrong:
  see above.
- It told the contracts session that "the wrapper must read" the sidecar, as if a new part were needed.
  `gale_rx.py` already does that work. Alex says that "wrapper" is wrong. What he wants in its place is not known.
- It did not say in its answers that the station's program is the present off-line decode.

### Not known

- What runs on the compute server today. The contracts session says greybeard-ale `087c7765`. Not checked.
- What Alex means by how it "worked before".
- Whether a cluster has any part in this. The contracts session wrote "compute cloud" and "cluster service".
  Alex's last words to the predecessor are "stop all cluster work" and "the cluster was a red herring".

## 4. Live sessions this session started

None. Its one worker (the hours program) has finished.

## 5. Peer sessions on the same problem

- `tyr-nodemap-marscom-contracts-orchestrator-1224-0952`: owns the contract. It waits for the answers above.
- The pi-cluster session: removed its recording decode work from the cluster (greybeard-pi-cluster `7b9a1b8`).

## 6. Alex's rulings in this task

- **Off-line modem.** He selected "Yes, those three": `m110a_rx`, `appc_rx`, `m110d_rx`, with the text "without
  the streaming options". The question was wrong about `m110d_rx --stream`, so do not use this ruling to forbid
  it. No issue yet.
- **Latest version.** He selected "Main, when I say": the service takes the newest main of mARScom-modem only
  when he says so, and each result records the version. No issue yet.
- **`m110d_rx --stream` on closed recordings: he did not answer.** He told the predecessor to disregard it. Do not
  put the same question to him again. Read the code first.
- "stop all cluster work" and "the cluster was a red herring".
- He wants Simplified Technical English, short, without jargon.
- Codex owned the suite until its session ended. Push to a suite repo only on his word.

## 7. First steps

1. Reply `ack <this file>` to the predecessor, with your first step.
2. Read `~/cc-dispatch-work/ALEX-STANDING-INSTRUCTIONS.md`.
3. Read `tools/recorded_decode.py` and the functions of `tools/gale_rx.py` named above, in full. Then read the
   three decoders' `main` files and `src/ale_rx.cpp`.
4. Write down one decode from start to end, with file and line. Then answer the contracts session's questions.

**Leave these alone:** the 99-hour test, the radio's Pi, its recordings and their copies in the store. They belong
to the predecessor. Never change or delete a recording. The store's address, recordings and results stay out of
Git and GitHub.
