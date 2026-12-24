"""Every file of the two changed child pins against the assembled trees, by blob hash, at old and new pins."""
import subprocess
import sys
from pathlib import Path

W = Path(sys.argv[1])
OLD, NEW = W/'old', W/'n1'


def tree(root):
    out = subprocess.check_output(['git', '-C', root, 'ls-tree', '-r', '-z', 'HEAD'], text=True)
    return {r.split('\t', 1)[1]: tuple(r.split('\t')[0].split()[::2]) for r in out.split('\0') if r}


def status(asm, idx, child):
    st, core = tree(asm/'station'), tree(asm/'station-core/P')
    mapped = {}
    for line in (idx/'station-files.txt').read_text().splitlines():
        owner, name, target = line.split()
        if 'mARScom-'+owner == child:
            mapped[name] = target
    blobs = {v[1] for v in st.values()} | {v[1] for v in core.values()}
    result = {}
    for name, rec in tree(asm/child).items():
        if name in mapped:
            result[name] = 'mapped equal' if st[mapped[name]] == rec else 'MAPPED DIFFERS'
        elif rec[1] in blobs:
            result[name] = 'unmapped, identical blob in a tree'
        else:
            result[name] = 'unmapped, ' + ('different file at same path' if name in st or name in core else 'absent')
    return result, tree(asm/child)


for child in ('mARScom-station', 'mARScom-modem'):
    before, a = status(OLD, W/'idx-old', child)
    after, b = status(NEW, W/'idx-patched', child)
    print(f'=== {child}: {len(before)} files at old pin, {len(after)} at new pin')
    for label in sorted(set(before.values()) | set(after.values())):
        print(f'  {label}: old {list(before.values()).count(label)}, new {list(after.values()).count(label)}')
    for name in sorted(set(a) | set(b)):
        if a.get(name) != b.get(name):
            print(f'  CHANGED {name}: old [{before.get(name, "no file")}] new [{after.get(name, "removed")}]')
    for name in sorted(after):
        if before.get(name) != after[name] and a.get(name) == b.get(name):
            print(f'  STATUS MOVED, FILE SAME {name}: {before.get(name)} -> {after[name]}')
    if [n for n, s in after.items() if s == 'MAPPED DIFFERS' and n != 'tools/harness_targets.json']:  # patched by ci/harness.patch
        sys.exit('mapped file differs')

for label, sub in (('station', 'station'), ('core', 'station-core/P')):
    a, b = tree(OLD/sub), tree(NEW/sub)
    changed = sorted(p for p in set(a) | set(b) if a.get(p) != b.get(p))
    print(f'=== assembled {label} tree, old pair to new pair: {len(changed)} changed of {len(b)}')
    for p in changed:
        print('  ' + ('A' if p not in a else 'D' if p not in b else 'M'), p)
print('tracked files under station tests/:', sum(p.startswith('tests/') for p in tree(NEW/'station')))
