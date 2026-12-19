"""Offline negative checks and actual bundle checks. No SSH or release lookup."""
import json
from pathlib import Path
import subprocess
import sys
import tempfile

base = Path(sys.argv[1]).resolve()
station = base / 'station'
sys.path.insert(0, str(station/'tools'))
import fresh_station as fresh
import suite_release as release

data = json.loads(Path(__file__).with_name('station-candidate.json').read_bytes())
core = release.check(station, data)
for field in ('format','base','tree','commit','core_base','core_tree','core_commit'):
    try:
        release.check(station, {**data, field:'0'*40})
    except ValueError:
        continue
    raise SystemExit('accepted wrong '+field)


def verify(root, bundle, sha, ref):
    with tempfile.TemporaryDirectory() as scratch:
        path = Path(scratch)/'candidate.bundle'
        path.write_bytes(bundle)
        heads = subprocess.check_output(['git','-C',root,'bundle','list-heads',path], text=True)
        if heads.strip() != sha+' '+ref:
            raise SystemExit('wrong bundle head '+heads)


for name in ('gangleri','har'):
    sha, bundle, switch = fresh.deploy_commit(str(station), data['base'], 'deploy/stations/'+name+'.map')
    if switch or sha != data['commit']:
        raise SystemExit('wrong station target')
    verify(station, bundle, sha, 'HEAD')
sha, bundle, ref = fresh.core_commit(str(core), data['core_base'], release.BRANCH)
if sha != data['core_commit'] or ref != 'refs/heads/'+release.BRANCH:
    raise SystemExit('wrong core target')
verify(core, bundle, sha, ref)
print('PASS paired release, seven negative cases and deployment bundle heads')
