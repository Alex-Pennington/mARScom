"""Assemble the suite from the index pins, with some repositories at other commits.

assemble.py INDEX DIR [OWNER=SHA...]

DIR receives idx (a copy of INDEX), ale, mars and s: the layout prepare-suite.sh makes, built by the
same station-tree.py. The release checks of prepare-suite.sh are left out: the suite jobs run them as
cases, so that a change which breaks one still gets every other check."""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import time

GITHUB = 'https://github.com/Alex-Pennington/'
BASES = (('ale', 'greybeard-ale-public', '76d5c2b940365713f88582571730d332f2f2e8e6'),
         ('mars', 'phoenix_nest_mars', 'f1e2d4024907cf46389875acc77d6846b5e70cc2'))


def run(*args, **kw):
    subprocess.run([str(a) for a in args], check=True, **kw)


def download(*args):
    for backoff in (2, 5, 10, 20, 30, None):
        try:
            return run(*args)
        except subprocess.CalledProcessError:
            if backoff is None:
                raise
            time.sleep(backoff)


def assemble(index, out, overrides):
    os.umask(0o022)
    index, out = Path(index).resolve(), Path(out).resolve()
    out.mkdir(parents=True, exist_ok=True)
    idx = out/'idx'
    shutil.copytree(index, idx, ignore=shutil.ignore_patterns('.git'))
    (out/'s').mkdir()
    for name, repo, sha in BASES:
        download('git', 'clone', '-q', GITHUB + repo, out/name)
        run('git', '-C', out/name, 'checkout', '-q', sha)
        (out/'s'/repo).symlink_to(out/name)
    if overrides:
        (idx/'ci/heads.txt').write_text(''.join(f'{o} {s}\n' for o, s in overrides.items()))
        (out/'scratch').mkdir()
        run(sys.executable, '-IB', idx/'ci/heads.py', idx, out/'ale', out/'scratch')
    for line in (idx/'station-pins.txt').read_text().splitlines():
        repo, sha = line.split()
        run('git', 'init', '-q', out/'s'/repo)
        download('git', '-C', out/'s'/repo, 'fetch', '-q', '--depth=1', GITHUB + repo + '.git', sha)
        run('git', '-C', out/'s'/repo, 'checkout', '-q', '--detach', sha)
    run(sys.executable, '-B', idx/'station-tree.py', '.', cwd=out/'s')
    return out


if __name__ == '__main__':
    assemble(sys.argv[1], sys.argv[2], dict(a.split('=', 1) for a in sys.argv[3:]))
