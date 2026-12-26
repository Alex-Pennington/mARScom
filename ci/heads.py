"""Move the index copy to the commits of ci/heads.txt: pins, file map and removals.

heads.py INDEX STATION_BASE_CHECKOUT SCRATCH

station-files.txt lists what differs from the station base. A head adds, changes and removes files,
so the lines follow the diff from the old pin to the head, and station-tree.py removes what went."""
from pathlib import Path
import subprocess
import sys

OWN = {'README.md', 'PROGRESS.md', '.gitignore', 'CMakeLists.txt'}  # the station's own, never overlaid


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args], text=True)


def target(owner, name):
    """The assembled path of a child file that station-files.txt does not name."""
    if owner == 'web':
        return name[9:] if name.startswith('operator/') else 'apps/gale-web/' + name
    if owner == 'audit':
        return name[8:] if name.startswith('harness/') else name
    for prefix in ('integration/', 'voice/'):
        if name.startswith(prefix):
            return name[len(prefix):]
    return name


def move(index, stationbase, scratch):
    base = {line.split('\t', 1)[1]: line.split()[2] for line in git(stationbase, 'ls-tree', '-r', 'HEAD').splitlines()}
    pins = dict(line.split() for line in (index/'station-pins.txt').read_text().splitlines())
    rows = [line.split() for line in (index/'station-files.txt').read_text().splitlines()]
    removed = []
    for line in (index/'ci/heads.txt').read_text().splitlines():
        owner, new = line.split()
        repo = 'mARScom-' + owner
        url = f'https://github.com/Alex-Pennington/{repo}.git'
        old, pins[repo] = pins[repo], new
        print(f'HEAD {repo} {old[:12]} -> {new[:12]}')
        if old == new or owner == 'network':
            continue
        tmp = scratch/(repo + '.git')
        subprocess.check_call(['git', 'init', '-q', '--bare', str(tmp)])
        git(tmp, 'fetch', '-q', '--depth=1', url, old, new)
        for change in git(tmp, 'diff', '--no-renames', '--raw', '--abbrev=40', old, new).splitlines():
            meta, name = change.split('\t', 1)
            was, status = meta.split()[2], meta.split()[4]
            if name.startswith('.github/'):
                continue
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
                added = status == 'A' and owner in ('web', 'station', 'modem', 'link')
                if shipped or added:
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
        tree.write_text(text.replace(mark, "git(station,'rm','-q','--ignore-unmatch','--',"
                                           "*(index/'ci-removed.txt').read_text().split())\n" + mark))


if __name__ == '__main__':
    move(*(Path(a).resolve() for a in sys.argv[1:4]))
