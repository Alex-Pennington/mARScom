# Phase 46 · Consecutive release qualification

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Release and earlier results](WRITES46.md) · [Hosted jobs](https://github.com/Alex-Pennington/mARScom/actions/runs/50546284084) · [Raw evidence and method](https://github.com/Alex-Pennington/mARScom-audit/tree/4b25fd70a70339492ffa8b9b6672511bbed12680/phase46confirm) · [Per-call exceptions](https://github.com/Alex-Pennington/mARScom-audit/blob/4b25fd70a70339492ffa8b9b6672511bbed12680/phase46confirm/evidence/results.json)

**Both hosted runners passed twice. The shared local VM failed twice. Keep Network #6 open.** The pinned candidate remains unqualified. No deployment, application source, API, scheduling policy or durability changes.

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

## Reproduce on a software-only host

From the index checkout, choose a fresh directory on a durable local filesystem. The [launcher](confirm46.sh) uses CPUs 0–3, Linux taskset, findmnt, a kernel that accepts 100 µs scheduling slices, Git access to the suite, CMake, C/C++ build tools, Python with jsonschema and the SQLite, OpenSSL, zlib and Expat development packages. Use dedicated CPU capacity and verify the storage backing independently. The launcher rejects tmpfs and ramfs. It cannot attest physical isolation.

```sh
bash confirm46.sh /path/on/durable-volume/new-run
```

It builds the pinned release, runs focused native and scheduling checks, keeps both writer files and station databases beneath the selected directory and runs two consecutive passes. The command preserves measurements.jsonl and decisions.txt on failure. Exit 1 with a qualification failure means at least one timing gate missed. A setup error or incomplete file cannot qualify. No radio services, live credentials or station databases are required.

The archive verifier checks the local binary against the [replay manifest](https://github.com/Alex-Pennington/mARScom-audit/blob/181e6049c4faa96f0f3b52c773f0797e51e4fe1b/phase46writes/evidence/replay/manifest.json) and checks both hosted sessions separately. The unchanged candidate already passed 418 baseline outcomes and timing checks, source contracts, 73 native tests, three Network tests and five simulated browser cases. The suite workflow checks earlier evidence as well as this confirmation. Archive consistency and strict qualification are separate results.
