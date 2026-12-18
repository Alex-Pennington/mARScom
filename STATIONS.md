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
