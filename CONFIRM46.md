# Phase 46 · Consecutive release qualification

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Release and earlier results](WRITES46.md) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50546284084) · [Raw evidence and method](https://github.com/Alex-Pennington/mARScom-audit/tree/4b25fd70a70339492ffa8b9b6672511bbed12680/phase46confirm) · [Per-call exceptions](https://github.com/Alex-Pennington/mARScom-audit/blob/4b25fd70a70339492ffa8b9b6672511bbed12680/phase46confirm/evidence/results.json)

**Both hosted runners passed twice. The shared VM and Gangleri failed both passes. Keep Network #6 open.** The pinned candidate remains unqualified. No deployment, application source, API, scheduling policy or durability changes.

## Uninstrumented runs

Every pass used the same 32 batches, two unpaced writers, 100 status calls and 100 deliveries per batch. Both original and direct status clients ran in each pass. We used the existing 1.946039 ms individual reference alongside all six batch gates. No instrumented diagnostic executable ran during either pass. We retained every sample.

| Host | Pass | Batch checks passed | Individual status misses out of 3,200 | Peak status ms | Foreground steal |
|---|---:|---:|---:|---:|---:|
| Shared local VM | 1 | 191/192 | 25 | 16.847 | 3.059% |
| Shared local VM | 2 | 186/192 | 13 | 8.347 | 2.127% |
| Hosted A | 1 | 192/192 | 0 | 0.521 | 0% |
| Hosted A | 2 | 192/192 | 0 | 0.779 | 0% |
| Hosted B | 1 | 192/192 | 0 | 0.837 | 0% |
| Hosted B | 2 | 192/192 | 0 | 0.734 | 0% |

Local pass 1 missed a control-client status p95 at 2.227 ms. Its 25 individual exceptions split 18 original and seven direct. Pass 2 missed three O inbox and three O frame ACK p95 checks. Peak inbox p95 was 41.955 ms and peak ACK p95 was 46.799 ms. The 13 individual exceptions split three original and ten direct.

The Linux steal counter records time the hypervisor took from the guest. We measured it across the whole writer and foreground window on CPUs 2 and 3. One cgroup throttling event occurred in pass 1 and none in pass 2. These totals cannot establish the cause of any particular miss. The [separate fixed-response control](https://github.com/Alex-Pennington/mARScom-audit/tree/07d67e198ea76d2bd9b9c1bc878cca1c722eff9a/phase46host) previously reproduced individual misses without SQLite or application work. The new hosted passes do not erase the earlier hosted storage outliers.

## Clean launcher check

A separate clean checkout on the same local VM assembled byte-identical sources. Both builds loaded the same SQLite library. The clean build embedded the local library search path, so we recorded its different binary hash and kept it separate. Both focused native tests passed. The launcher collected all 64 batches and exited 1 as intended when timing failed.

| Pass | Batch checks passed | Individual status misses out of 3,200 | Peak status ms | Foreground steal |
|---|---:|---:|---:|---:|
| 1 | 191/192 | 21 | 21.698 | 2.675% |
| 2 | 188/192 | 17 | 31.877 | 3.792% |

These four local passes used one shared VM. Qualification on a separate local software runner remains outstanding. No self-hosted runner was selected because GitHub denied runner-list access and no approved runner label was available.

## Gangleri shared station

[Tyr-lead’s report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7884834128) · [Independent checker](https://github.com/Alex-Pennington/mARScom-audit/blob/b8730956fdb4d001e6b5a1925a83dab730ba2f4c/phase46confirm/gangleri.py) · [Results by gate](https://github.com/Alex-Pennington/mARScom-audit/blob/b8730956fdb4d001e6b5a1925a83dab730ba2f4c/phase46confirm/evidence/gangleri-summary.json)

The pinned d95506f launcher completed on Linux 6.14 with local ext4 NVMe storage. Tyr-lead ran the scheduler preflight and both passes. All 64 records show 100,000 ns. The live station shared CPUs 0–3. Admission measured only the delegated cgroup, so zero measured busy cores cannot establish host idleness. The launcher used umask 022 and a local jsonschema installation after setup problems. No latency or workload changes were reported.

| Pass | Batch checks passed | O enqueue misses | O inbox misses | O ACK misses | P enqueue misses | Individual status misses | Peak status ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| 1 | 184/192 | 2 | 3 | 2 | 1 | 8/3,200 | 11.762222 |
| 2 | 174/192 | 2 | 8 | 6 | 2 | 10/3,200 | 14.640305 |

Both status batch metrics passed throughout. Worst O inbox p95 reached 32.163 and 57.277 ms respectively against 20.819561 ms. O frame ACK p95 reached 157.062 ms in pass 1. The measurements alone do not identify the cause.

The checker validates session continuity, order and the reported binary digest. It independently sorts the raw samples, compares every batch value to the release scorer and reproduces decisions.txt and the reported exit 1. The executable was unavailable for independent hashing. With the original handoff files, run `python3 -B phase46confirm/gangleri.py /path/to/handoff` from mARScom-audit. The JSON report records both failures. The earlier archive below excludes Gangleri.

## Batch limits and misses

We recalculated all 1,536 batch values from the archived samples. Each column covers two consecutive passes of 32 batches each. Counts show misses. No Saga data is included.

| Metric | Limit (ms) | Shared VM | Shared VM fresh build | Hosted A | Hosted B |
|---|---:|---:|---:|---:|---:|
| O enqueue p95 | 9.309444 | 0 | 0 | 0 | 0 |
| O inbox p95 | 20.819561 | 3 | 1 | 0 | 0 |
| O frame ACK p95 | 27.851160 | 3 | 3 | 0 | 0 |
| P enqueue p95 | 11.793427 | 0 | 0 | 0 | 0 |
| Status median | 1.643500 | 0 | 0 | 0 | 0 |
| Status p95 | 1.946039 | 1 | 1 | 0 | 0 |

For each priority, delivery p95 is the 24th sorted observation of 25. Status p95 is the 95th of 100. Each VM session also had 38 individual status calls over 1.946039 ms out of 6,400. Both hosted sessions had zero. A slow call can affect a batch metric, so report the counts separately.

## Saga setup failure

[Tyr-lead started the pinned launcher](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7884398975) on local ext4 with modem workers confined to CPUs 4–5. Other services shared CPUs 0–3. [The report](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7884427970) records a successful build and two passing native tests, followed by exit 1 during scheduler setup on Ubuntu Linux 6.8.0. Tyr-lead reported SHA-256 `3c83defe27c4cc7d9cfa741e36ea3f6f55dfc52d7f282ec3194fb03c31223bbf` for the executable. No binary was supplied for independent hashing.

**Neither pass started.** The [launcher](https://github.com/Alex-Pennington/mARScom/blob/d95506fcc9c1809d2deb8f6225fb8cb857029319/confirm46.sh#L14-L27) exits if the scheduler test fails before collection. Neither output file was produced. Saga contributes no observations to the tables above.

The [helper](https://github.com/Alex-Pennington/mARScom-apps/blob/8a606962a2cab4b7afe012457d631b4f7bead03c/appliance/packaging/short-slice.c) checks the 100,000 ns slice, policy and nice value together. A local control passed. Simulating a successful set followed by a different runtime on readback reproduced the reported assertion and exit 1. This verifies the failure path. The precise kernel cause on Saga remains unconfirmed.

Before allocating another run, check the candidate host from the pinned mARScom-apps checkout at `8a60696` in a fresh working directory with an executable temporary filesystem.

```sh
(
  set -eu
  probe=$(mktemp -d)
  cc -Wall -Wextra -Werror appliance/packaging/short-slice.c -o "$probe/short-slice"
  python3 -B verification/test_slice.py "$probe/short-slice"
)
```

Keep the original launcher and limits. Verify one binary and session across 64 batches, then score each pass separately against 192 batch checks and 3,200 individual calls.

## Reproduce on a software-only host

From the index checkout, choose a fresh directory on a durable local filesystem. The [launcher](confirm46.sh) uses CPUs 0–3, Linux taskset, findmnt, a kernel that accepts 100 µs scheduling slices, Git access to the suite, CMake, C/C++ build tools, Python with jsonschema and the SQLite, OpenSSL, zlib and Expat development packages. Use dedicated CPU capacity and verify the storage backing independently. The launcher rejects tmpfs and ramfs. It cannot attest physical isolation.

```sh
bash confirm46.sh /path/on/durable-volume/new-run
```

It builds the pinned release, runs focused native and scheduling checks, keeps both writer files and station databases beneath the selected directory and runs two consecutive passes. A completed scoring run preserves measurements.jsonl and decisions.txt even when timing fails. Exit 1 alone cannot distinguish setup failure from a timing miss. A setup error or incomplete file cannot qualify. No radio services, live credentials or station databases are required.

The archive verifier checks the local binary against the [replay manifest](https://github.com/Alex-Pennington/mARScom-audit/blob/181e6049c4faa96f0f3b52c773f0797e51e4fe1b/phase46writes/evidence/replay/manifest.json) and checks both hosted sessions separately. The unchanged candidate already passed 418 baseline outcomes and timing checks, source contracts, 73 native tests, three Network tests and five simulated browser cases. The suite workflow checks earlier evidence as well as this confirmation. Archive consistency and strict qualification are separate results.
