"""Assemble two reproducible local fast-forwards. Never modify either base."""
from pathlib import Path
import os
import shutil
import subprocess
import sys

base = Path(sys.argv[1]).resolve()
index = Path(__file__).resolve().parent
station = base/'station'
core = base/'station-core/P'
pins = dict(line.split() for line in (index/'station-pins.txt').read_text().splitlines())
os.environ['GIT_CONFIG_NOSYSTEM']='1'
os.environ['GIT_CONFIG_GLOBAL']=os.devnull


def git(root,*args):
    return subprocess.check_output(['git','-C',root,*args],text=True).strip()


def clone(name,dest,sha):
    git(base,'clone','-q','--no-local','--no-checkout',str(base/name),str(dest))
    git(dest,'remote','remove','origin')
    git(dest,'checkout','-q','--detach',sha)


for repo,sha in pins.items():
    if git(base/repo,'rev-parse','HEAD')!=sha or git(base/repo,'status','--porcelain','-uno'):
        sys.exit('wrong or dirty assembly source: '+repo)
if station.exists() or core.parent.exists():
    sys.exit('assemble in a fresh workspace')
# Keep the original assembly timestamp when ownership changes but both trees match.
epoch=1798450864
for who in ('AUTHOR','COMMITTER'):
    os.environ.update({f'GIT_{who}_DATE':f'@{epoch} +0000', f'GIT_{who}_NAME':'mARScom',
                       f'GIT_{who}_EMAIL':'build@localhost'})
clone('greybeard-ale-public',station,'76d5c2b940365713f88582571730d332f2f2e8e6')
clone('phoenix_nest_mars',core,'f1e2d4024907cf46389875acc77d6846b5e70cc2')
# Preserve the parent's non-appliance support files. Replace the entire appliance.
(core/'src/appliance-core').rename(core.parent/'base-appliance')
subprocess.run([sys.executable,'-B','mARScom-apps/assemble.py','mARScom-network',
                'mARScom-contracts',core/'src/appliance-core'],cwd=base,check=True)
git(core,'add','-f','-A','--','src/appliance-core')
git(core,'commit','-qm','Assemble mARScom appliance core')
git(core,'branch','marscom-release','HEAD')
targets=set()
for line in (index/'station-files.txt').read_text().splitlines():
    owner,name,target=line.split()
    layer='mARScom-'+owner
    src=base/layer/name
    dst=station/target
    if (layer not in pins or not src.resolve().is_relative_to(base/layer)
        or not dst.resolve().is_relative_to(station) or target in targets):
        sys.exit('invalid or duplicate overlay '+line)
    git(base/layer,'ls-files','--error-unmatch','--',name)
    targets.add(target)
    dst.parent.mkdir(parents=True,exist_ok=True)
    shutil.copy2(src,dst)
git(station,'add','-f','--',*sorted(targets))
# The overlay only adds and changes files. Base files that a child no longer has are listed by station path.
removed=(index/'station-removed.txt').read_text().split()
if targets.intersection(removed):
    sys.exit('removed files are also overlaid: '+str(sorted(targets.intersection(removed))))
if removed:
    git(station,'rm','-q','--',*removed)
tests=set(git(station,'ls-files','tests','scripts/test_*').splitlines())
if tests - targets:
    sys.exit('tests missing from the suite owner map: '+str(sorted(tests-targets)))
# A child's file that the map does not name leaves the base's old copy in the release: stop. The root documents and
# build files of a child are its own, and the network's files are all in the core.
own={'README.md','PROGRESS.md','CLAUDE.md','.gitignore','CMakeLists.txt'}|targets|set(removed)
def blobs(root,*args):
    rows=(row.split('\t',1) for row in git(root,*args).splitlines())
    return {name:meta.split() for meta,name in rows}
def places(repo,name):
    # The station has the screen program below apps/gale-web, and the files of its operator folder at the top.
    return {name,'apps/gale-web/'+name,name.removeprefix('operator/')} if repo=='mARScom-web' else {name}
mapped={tuple(line.split()[:2]) for line in (index/'station-files.txt').read_text().splitlines()}
held={name:meta[1] for name,meta in blobs(station,'ls-files','-s').items()}
stale=[repo+' '+name for repo in pins if repo!='mARScom-network'
       for name,meta in blobs(base/repo,'ls-tree','-r','HEAD').items()
       if (repo.removeprefix('mARScom-'),name) not in mapped
       and any(at not in own and held.get(at,meta[2])!=meta[2] for at in places(repo,name))]
if stale:
    sys.exit('old base files in place of pinned ones, missing from station-files.txt: '+str(stale))
git(station,'commit','-qm','Assemble mARScom station and test harness')
for dest in (station,core):
    print(dest.name,git(dest,'rev-parse','HEAD'),git(dest,'rev-parse','HEAD^{tree}'))
