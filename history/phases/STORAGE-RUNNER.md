# Phase 17 · Storage runner handoff

[Network #6](https://github.com/Alex-Pennington/mARScom-network/issues/6) · [Probe source](https://github.com/Alex-Pennington/mARScom-audit/tree/f3348ec75f5a5be5c84a41e91296f8764e60f7b2/phase17)

The bench agent owns any work on a lab machine. Use an idle window separate from radio measurements. This test starts a disposable software loopback pair only. Leave radio devices, services, PTT, credentials and existing station databases untouched.

## Check before building

Use the existing Linux host if it has two independent durable disks. A VM with two separately attached durable block volumes also works. Confirm the actual backing storage with the host owner. Two mount points on the same disk do not qualify. Do not repartition or format anything for this run.

Use CPUs 0, 1 and 2 with at least three CPU equivalents available, Linux cgroup v2, schedstat, Python 3 with jsonschema, Git, util-linux, GCC/G++, CMake, SQLite, OpenSSL 3, Expat and zlib development headers. Use an unprivileged account with two writable scratch directories on existing local ext4 or XFS mounts. Set DB_DIR and WRITER_DIR to their absolute paths. Avoid live station data and network filesystems.

```bash
lsblk -o NAME,TYPE,SIZE,FSTYPE,MOUNTPOINTS
findmnt -T "$DB_DIR" -o TARGET,SOURCE,FSTYPE,MAJ:MIN
findmnt -T "$WRITER_DIR" -o TARGET,SOURCE,FSTYPE,MAJ:MIN
```

Stop if the storage cannot be verified. Record the blocker without publishing machine names, device serials or private paths.

## Run from the mARScom index checkout

The preparation script fetches four pinned public child revisions into a new directory. It does not start the appliance. The preflight checks filesystem types, device ancestry, CPU affinity and scheduler counters. The runner deliberately rejects ambiguous layouts, including device-mapper stacks.

```bash
set -e
bash prepare-storage.sh storage17
cd storage17
python3 -B mARScom-audit/phase17/storage.py . "$DB_DIR" --writer-dir "$WRITER_DIR" --preflight
```

When the host is idle, run this command from storage17. It builds the Release executable, checks CPU capacity and runs the comparison once.

```bash
bash ../storage-check.sh "$DB_DIR" "$WRITER_DIR"
```

The pair keeps its database on disk 1. The same CPU worker hashes without writes, writes to disk 1 and writes to disk 2, then repeats in reverse. The database and WAL remain together. Each condition has six uninstrumented batches and two diagnostic batches. No competing files or databases persist after normal completion.

## Return the evidence

Keep storage.json even if a timing check fails. Generate the report from the saved run without rerunning measurements.

```bash
python3 -B mARScom-audit/phase17/report.py storage.json > storage-summary.json
```

Return the two JSON files, the exit status and confirmation of independent durable backing to the project owner. Report timing failures and any concurrent jobs. A successful preflight or single-disk control cannot close the issue. Compare the same-disk and separate-disk WAL p95, scheduler waits and all three ACP127-O gates before drawing conclusions.
