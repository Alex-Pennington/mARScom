"""Read-only check for a clean offline assembly. Does not authorize deployment."""
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys

index=Path(__file__).resolve().parent


def digest(path):
    if path.is_symlink():
        raise ValueError('unexpected symlink '+str(path))
    return hashlib.sha256(path.read_bytes()).hexdigest()


def source_id(root):
    if not root.is_dir() or root.is_symlink():
        raise ValueError('missing source directory')
    records=[]
    for path in sorted(root.rglob('*')):
        if path.is_symlink():
            raise ValueError('unexpected symlink '+str(path))
        if not path.is_dir():
            records.append([path.relative_to(root).as_posix(),bool(path.stat().st_mode&0o111),digest(path)])
    return hashlib.sha256(json.dumps(records,separators=(',',':')).encode()).hexdigest()


def git(root,*args):
    env={k:v for k,v in os.environ.items() if not k.startswith('GIT_')}
    return subprocess.check_output(['git','--no-optional-locks','--no-replace-objects','-C',root,
                                    '-c','core.fsmonitor=false',*args],text=True,env=env).strip()


def check(base):
    expected=json.loads((index/'station-candidate.json').read_text())
    for name in ('station-pins.txt','station-files.txt'):
        if digest(index/name)!=expected[name]:
            raise ValueError('index inputs changed: '+name)
    for line in (index/'station-pins.txt').read_text().splitlines():
        repo,sha=line.split()
        if git(base/repo,'rev-parse','HEAD')!=sha:
            raise ValueError('revision mismatch: '+repo)
    station=base/'station'
    for ref,field in [('HEAD','commit'),('HEAD^{tree}','tree'),('HEAD^','base')]:
        if git(station,'rev-parse',ref)!=expected[field]:
            raise ValueError('station '+field+' mismatch')
    if git(station,'status','--porcelain','--untracked-files=normal'):
        raise ValueError('station checkout changed')
    sys.path.insert(0,str(station/"tools"))
    import suite_release
    suite_release.check(station,expected)
    if source_id(base/'station-core/P/src/appliance-core')!=expected['core']:
        raise ValueError('assembled core source mismatch')
    print('Offline source match',expected['commit'],expected['core'])


if __name__=='__main__':
    if len(sys.argv)!=2:
        sys.exit('usage: check-candidate.py ASSEMBLY_ROOT')
    check(Path(sys.argv[1]).resolve())
