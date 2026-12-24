"""Temporary. Move the index copy to the refs of ci/heads.txt: pins, file map and removals.

heads.py INDEX STATION_BASE_CHECKOUT SCRATCH

station-files.txt lists what differs from the station base. A head adds, changes and removes files,
so the lines follow the diff from the old pin to the head, and station-tree.py removes what went."""
from pathlib import Path
import re
import subprocess
import sys

index, stationbase, scratch = (Path(a).resolve() for a in sys.argv[1:4])
OWN = {'README.md', 'PROGRESS.md', '.gitignore', 'CMakeLists.txt'}  # the station's own, never overlaid


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args], text=True)


def target(owner, name):
    if owner == 'web':
        return name[9:] if name.startswith('operator/') else 'apps/gale-web/' + name
    if owner == 'audit':
        return name[8:] if name.startswith('harness/') else name
    for prefix in ('integration/', 'voice/'):
        if name.startswith(prefix):
            return name[len(prefix):]
    return name


base = {line.split('\t', 1)[1]: line.split()[2] for line in git(stationbase, 'ls-tree', '-r', 'HEAD').splitlines()}
pins = dict(line.split() for line in (index/'station-pins.txt').read_text().splitlines())
rows = [line.split() for line in (index/'station-files.txt').read_text().splitlines()]
removed = []
for line in (index/'ci/heads.txt').read_text().splitlines():
    if not line.strip() or line.startswith('#'):
        continue
    owner, ref = line.split()
    repo = 'mARScom-' + owner
    url = f'https://github.com/Alex-Pennington/{repo}.git'
    if not re.fullmatch('[0-9a-f]{40}', ref):
        found = subprocess.check_output(['git', 'ls-remote', url, 'refs/heads/' + ref], text=True).split()
        if not found:
            sys.exit(f'no branch {ref} in {repo}')
        ref = found[0]
    old, pins[repo] = pins[repo], ref
    print(f'HEAD {repo} {old[:12]} -> {ref[:12]} ({line.split()[1]})')
    if old == ref or owner == 'network':
        continue
    tmp = scratch/(repo + '.git')
    subprocess.check_call(['git', 'init', '-q', '--bare', str(tmp)])
    git(tmp, 'fetch', '-q', '--depth=1', url, old, ref)
    diff = git(tmp, 'diff', '--no-renames', '--raw', '--abbrev=40', old, ref)
    for change in diff.splitlines():
        meta, name = change.split('\t', 1)
        was, status = meta.split()[2], meta.split()[4]
        mapped = [r for r in rows if r[0] == owner and r[1] == name]
        to = mapped[0][2] if mapped else target(owner, name)
        if status == 'D':
            if mapped:
                rows.remove(mapped[0])
            if to in base and (mapped or base[to] == was):
                removed.append(to)
                print(f'  REMOVE {to}')
        elif not mapped and name not in OWN:
            shipped = base.get(to) == was
            new = status == 'A' and owner in ('web', 'station', 'modem', 'link')
            if shipped or new:
                rows.append([owner, name, to])
                print(f'  MAP {owner} {name} -> {to}')
(index/'station-pins.txt').write_text(''.join(f'{r} {s}\n' for r, s in pins.items()))
(index/'station-files.txt').write_text(''.join(' '.join(r) + '\n' for r in rows))
(index/'ci-removed.txt').write_text(''.join(t + '\n' for t in removed))
if removed:
    tree = index/'station-tree.py'
    text = tree.read_text()
    mark = "tests=set(git(station,'ls-files'"
    if text.count(mark) != 1:
        sys.exit('station-tree.py has no single place for the removals')
    tree.write_text(text.replace(mark, "git(station,'rm','-q','--ignore-unmatch','--',*(index/'ci-removed.txt').read_text().split())\n" + mark))
