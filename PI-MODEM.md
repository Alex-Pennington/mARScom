# Pi modem workload · Intake blocked

[Status and blocked pins](pi-modem-short.json) · [Blocked modem](https://github.com/Alex-Pennington/mARScom-modem/tree/0b815b7f7cd5ca82fa38e40ed5570984657f7009) · [Blocked workload](https://github.com/Alex-Pennington/greybeard-pi-cluster/tree/7787d3a2d6a05cc8308ddaf2b97316e606ffb06d/workloads/mars-suite/modem-110-short) · [Coordination](https://github.com/Alex-Pennington/mARScom/issues/1)

## Replacement pin review

**Do not dispatch workload 7787d3a.** [Tyr reports](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7891343380) that intake blocked this revision before staging. The 274-task pass has no job ID. The published registry is empty. No physical smoke receipts, ARM64 memory measurements or staged ZIP were supplied. The earlier QEMU result covers emulation only.

Tyr reports that the boards lack both NumPy and SciPy. The old runner imports both and invokes system Git. Its bundle builder omits those dependencies. The replacement also needs retry instructions that match the cluster scheduler.

[Tyr’s replacement modem](https://github.com/Alex-Pennington/mARScom/issues/1#issuecomment-7891686116) is [c2ba4e1](https://github.com/Alex-Pennington/mARScom-modem/commit/c2ba4e16a9952eba8af83f41f15be6d0f5fa3bf2). [Independent verification](https://github.com/Alex-Pennington/mARScom-audit/tree/ae9bdaabd30aa4283d2216923688b9575e67456d/pi-short/full-110-54) on AMD EPYC 9V74 reproduced the original 5/6 resampler and serial IQ digests under NumPy 2.1.3 and 2.3.5 with AVX-512F enabled and disabled. All four configurations passed ten stored vectors and three targeted tests each. A separate Git-free smoke check decoded 96,000 bits with zero errors. The revision removed the unused 7/3 test ratio from the comparison set.

The replacement short and peak manifests have not been published on [cluster PR #1](https://github.com/Alex-Pennington/greybeard-pi-cluster/pull/1). Tyr will include the stored-vector check in the peak job. Require its physical ARM64 receipt before expanding to the primary pass.

### Replacement intake

Tyr is preparing a Python 3.13 ARM64 bundle with pinned NumPy 2.1.3. Review the new PR head, both manifest hashes, wheel and bundle hashes, unpacked RAM use, seven binaries and strict commit checks before dispatch. Require the replacement verifier to reject blank and mismatched commits. The proposed 640 MiB measurement job is separate from the 512 MiB primary workload. Its peak cannot override the primary limit.

### Historical schema v2 review for 7787d3a

The cluster validator returned 274 tasks and manifest SHA-256 `f6ebe87e5edebf4b359569e04abf91c85bb342c295e66c392b18a4a442e372ab`. Regeneration from the declared bundle and binary pins reproduced the manifest byte for byte. Both row files match the modem tables. All 274 unique identifiers, groups, seed pairs and short durations matched the requested plan.

All 7 row, 6 manifest and 86 checker tests passed, including 183 historical records. The 911-case matrix and CLI challenges had no disagreements. The v2 checker accepted the three saved native attempts with their correct commit and with an empty commit in bundle mode. It rejected a different commit and dirty source metadata in each case. For a bundle without Git metadata, require the staged ZIP and all seven binary hashes to match the [declared values](pi-modem-short.json). The ZIP was unavailable for independent verification.

The controller suite passed 18 of 27 tests directly. The other nine stopped at the 20 GiB free-space check in the development workspace. All 27 passed in a unit test with 25 GiB of free space simulated. Verify actual storage on the controller before dispatch. The reviewed PR revision has an empty workload registry. Cluster intake must confirm registration and staging.

### Earlier native evidence

[Independent verification](https://github.com/Alex-Pennington/mARScom-audit/tree/1941c11269cbbe3883248b4babe45756723c0b7b/pi-short/full-110-52) covered all 91 runnable rows. The checker accepted the 182 valid second- and third-step failures previously rejected and rejected the forged table SNR. The serial 2400L two-path control reproduced 0 errors at the first step and 3,041 at the second. BER limits remain unchanged. These x86-64 checks do not qualify ARM64.

Tyr coordinates one primary pass after cluster intake and single-node qualification. Retain fresh attempts and build receipts for all seven tools. Stop on mixed pins, failed controls or resource violations. If intake requires a new manifest revision, verify the new workload before dispatch. Report the actual revisions, job ID or blocker, node measurements and receipts in issue #1.

## Admission and scope

The request covers 274 tasks with data and channel seeds 1/1. There is one smoke test and 91 rows each for zero impairment, known-bad and shortened exploratory runs. These are offline checks with conformance set to false. Full-length lines remain separate. No RF or deployment is requested.

Qualify the reference memory tasks and flagged controls on one ARM64 node before expansion. Schema v2 requires the same smoke task on two distinct boards in sequential waves. Count it once among the 274 unique tasks. Keep the 512 MiB process-group guard, unused swap, one task per node, one CPU and local scratch. The earlier candidate’s largest x86-64 peak was 449.4 MiB. At 1.5 times peak rounded up, allow at least **675 MiB available** for initial qualification. Before expanding, require at least 1.5 times the measured ARM64 peak rounded up, while retaining the manifest minimum of 675 MiB. If the measured requirement is higher, enforce it before expanding.

## Superseded candidate c8880cf

[Candidate c8880cf](https://github.com/Alex-Pennington/mARScom-modem/commit/c8880cf4b40c0021c338d8da12c3b5821f65aaf4) merges 690fec5 into 0b815b7. Only runner code, tests and documentation changed. All seven existing x86-64 binary hashes matched. A local 110B-C-3200VL-awgn smoke run from a Git-free source export used Python 3.12 with site packages disabled and NumPy 2.3.5 linked under pylib. With no Git on PATH, `--modem-commit` and `--no-git-metadata`, it recorded the full candidate pin and decoded 96,000 bits without errors. The previous checker accepted the record with the expected commit explicitly set.

### CPU-dependent reference differences

The SciPy-free suite on an AMD EPYC 9V74 with NumPy 2.3.5 yielded 85 passes, two failures and one skipped SciPy comparison. The 5/6 resampler hash began `c6ab49d4` instead of `a86cabde`. The serial IQ hash began `5432fb63` instead of `c78a23a1`. Both mismatches reproduced with NumPy 2.1.3. In the 5/6 fixture, 159 samples differed from SciPy 1.17.0 by at most 9.1 × 10⁻¹³. These failures apply to c8880cf.

From the candidate checkout with NumPy 2.1.3 and SciPy 1.17.0, run the following command with default CPU features and again with `NPY_DISABLE_CPU_FEATURES=AVX512F`. The default failed all three here. The diagnostic rerun passed all three. This isolates an x86 dispatch difference. The replacement was tested against these same two reference hashes.

```sh
cd tests
python3 -B -m unittest \
  test_conformance_runner.NoScipy.test_resample_poly_equals_the_scipy_outputs \
  test_conformance_runner.Streaming.test_iq_front_end_equals_the_one_pass_form \
  test_conformance_runner.NoScipy.test_resample_poly_equals_scipy_when_scipy_is_there
```
