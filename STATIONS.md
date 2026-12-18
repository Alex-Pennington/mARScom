# Public station integration

[Issue 1](https://github.com/Alex-Pennington/mARScom/issues/1) tracks the transition. The assembly starts at Greybeard 76d5c2b, preserves the Phase 21 suite overlays including Phase 14 interlocks, and applies [child sources](station-files.txt) at [these revisions](station-pins.txt). The new harness lives in Station. Run it from the assembled tree because it imports tools and invokes binaries across layers.

From the index checkout with a fresh destination, run

```sh
bash verify-phase21.sh candidate
(cd candidate && bash ../station-assembly.sh)
bash station-offline.sh candidate/station
```

Use a short workspace path outside system temp for socket tests. The offline gate covers harness planning, fake deployments, browser tap logic, voice and real 5066 nodes on a simulated channel. It does not qualify a live station. Build the matching core with Apps and Network from the suite release and check its service directory with `appliance-core --check-services DIR`. Public runs leave MARSCOM_PRIVATE_VOICE unset. No private codec is needed.

## Bench handoff

Keep the station lock with the lead. The local candidate commit descends from 76d5c2b. The operator must promote that exact reviewed commit to the approved Saga main and stage the matching core before a deploy. Keep the Saga ancestry check, the one-master bare files check and both station locks intact. The index never pushes to Saga. Keep the single authorized address per station from issue 1 in the private bare files. Keep station maps, radio settings, recordings and credentials outside Git. The example maps in Station are templates only.

After promotion, the bench agent can use the established operator mirror and the assembled station checkout. Review the plan, run the preflight in docs/harness.md and only under the station lock run

```sh
python3 -I tools/harness.py run t0 t1 choice6 --stations --slot choice6 --no-reuse
```

The plan includes both fresh deployments with peer maps, then T2 and T3. A timeout does not establish ARQ success. Record each tier's exit code and the candidate commit. Keep the issue open until the bench confirms all tiers.

## Offline checks for issue 1

The suite incorporates all 45 changed paths between 9e790b61 and 76d5c2b. The native service validator accepted the Station directory without the obsolete keying field. The Apps and Network test fixtures use the same address pattern and retain their existing payload modes. The public station plan and test fixture stay separate. The operator examples are tracked as templates. Actual Gangleri and Har deployment maps remain ignored.

| Check | Result |
| --- | --- |
| Fresh provisioning, including peer-map replacement | 322 passed |
| Fake deployments | 171 passed |
| ALE walk with stub kiosks | 169 passed |
| ARQ control with rebuilt 5066 node and channel | 65 passed |
| Harness | 152 passed, 1 skipped |
| Frame taps, state tap and T6 video logic | 24 passed |
| Service tables | 50 passed |
| Voice | 56 passed, 2 skipped |
| Keying with fake devices | 239 passed, 27 skipped |
| Browser walk logic and screenshots | 50 passed, 1 skipped |

Use a Python environment with pyserial, NumPy, SciPy and the suite's other test dependencies installed in the interpreter used by isolated Python. The fake deployment tests now inspect a private simulated process table. The harness handles Linux kernels lacking the optional task children file by checking direct parent IDs for adopted processes. The public suite builds without a private codec. The timing fixtures for the video tests contain no media.

All 298 receiver cases passed across the partitioned suite and a targeted rerun. The existing-directory fixture now sets the intended mode explicitly. The case passed under both 0077 and 0022 umasks. This only changes the private test directory.
