"""Decide the suite jobs for one pull request or push. Prints why, writes jobs/head/base to GITHUB_OUTPUT.

The harness picks the targets for the changed paths (tools/harness.py select). This file only translates a
child repository's paths to the assembled tree and adds what ci/repos.json lists for that repository."""
import fnmatch
import json
import os
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from assemble import GITHUB, assemble  # noqa: E402
from heads import OWN, target  # noqa: E402

CORE = 'station-core/P/src/appliance-core/'
SHA = re.compile(r'[0-9a-f]{40}')


def git(root, *args):
    return subprocess.check_output(['git', '-C', str(root), *args], text=True).strip()


def fail(message):
    print(f'::error title=suite plan::{message}')
    sys.exit(1)


def resolve(repo, ref):
    """A commit of a suite repository named by a full SHA, pull/N or a branch."""
    if SHA.fullmatch(ref):
        return ref
    if not re.fullmatch(r'[A-Za-z0-9._/-]+', ref) or ref.startswith('-'):
        fail(f'Suite-With: bad ref {ref!r}')
    full = f'refs/{ref}/head' if re.fullmatch(r'pull/[0-9]+', ref) else f'refs/heads/{ref}'
    found = subprocess.check_output(['git', 'ls-remote', f'{GITHUB}mARScom-{repo}.git', full], text=True).split()
    if not found:
        fail(f'Suite-With: mARScom-{repo} has no {ref}')
    return found[0]


def suite_with(body, own):
    """Lines "Suite-With: mARScom-NAME@REF" in the pull request body."""
    out = {}
    for name, ref in re.findall(r'(?im)^suite-with:[ \t]*mARScom-([a-z]+)@(\S+)[ \t\r]*$', body or ''):
        if name == own:
            fail(f'Suite-With names this repository, mARScom-{name}')
        out[name] = resolve(name, ref)
    return out


def assembled_path(repo, name, rows):
    """Where a child file is in the assembled tree, or None when it is not part of it."""
    if (repo, name) in rows:
        return rows[repo, name]
    if name.startswith('.github/') or name in OWN:
        return None
    top = name.split('/')[0]
    if repo == 'apps':
        return CORE + name.removeprefix('appliance/') if top in ('appliance', 'guide') else None
    if repo == 'network':
        return CORE + name if top in ('src', 'host', 'tests') else None
    if repo == 'contracts':
        return None if name.endswith('.md') else CORE + 'contracts/' + name
    if (repo == 'audit' and top != 'harness') or (repo == 'web' and top == 'verification'):
        return None
    return target(repo, name)


def expand(patterns, ids):
    out = []
    for pattern in patterns:
        hit = [i for i in ids if fnmatch.fnmatchcase(i, pattern)]
        out += [i for i in (hit or [pattern]) if i not in out]
    return out


def group(cases, grouping):
    """Split cases into jobs.json's jobs, each case in the first job that names it."""
    left, out = list(cases), []
    for job in grouping:
        mine = [c for c in left if any(fnmatch.fnmatchcase(c, p) for p in job['cases'])]
        left = [c for c in left if c not in mine]
        if mine:
            out.append(dict(job, cases=' '.join(mine)))
    return out


def output(**values):
    with open(os.environ['GITHUB_OUTPUT'], 'a') as f:
        for key, value in values.items():
            f.write(f'{key}={value}\n')


def main():
    index = HERE.parent
    repo, temp = os.environ['SUITE_REPO'], Path(os.environ['RUNNER_TEMP'])
    lists = json.loads((HERE/'repos.json').read_text())
    if repo not in lists or repo in ('documents', 'not_hosted', 'not_in_whole_tier', 'about'):
        fail(f'unknown suite repository {repo!r}')
    head, before, number = os.environ['HEAD_SHA'], os.environ.get('BASE_SHA', ''), os.environ.get('PR_NUMBER', '')
    child = temp/'child'
    subprocess.check_call(['git', 'clone', '-q', '--filter=blob:none', f'{GITHUB}mARScom-{repo}.git', str(child)])
    git(child, 'fetch', '-q', 'origin', f'refs/pull/{number}/head' if number else head)
    if not SHA.fullmatch(before) or not before.strip('0'):
        before = git(child, 'rev-parse', head + '^')
    base = git(child, 'merge-base', before, head)
    changed = git(child, 'diff', '--name-only', '--no-renames', base, head).splitlines()
    others = suite_with(os.environ.get('PR_BODY', ''), repo)
    heads = {repo: head, **others}
    print(f'mARScom-{repo}: {len(changed)} changed paths, base {base[:12]}, head {head[:12]}')
    for name, sha in others.items():
        print(f'Suite-With: mARScom-{name} at {sha[:12]} on the head side, its pin on the base side')

    documents = bool(changed) and all(p.endswith('.md') or p == 'LICENSE' for p in changed)
    out = assemble(index, temp/'plan', heads)
    station = out/'s/station'
    manifest = json.loads((station/'tools/harness_targets.json').read_text())
    ids = [t['id'] for t in manifest['targets']]

    picked = []
    if documents:
        print('Documents only: the document checks run, nothing else.')
        picked = expand(lists['documents'], ids)
    else:
        rows = {(o, n): t for o, n, t in (line.split() for line in (out/'idx/station-files.txt').read_text().splitlines())}
        paths = []
        for name in changed:
            path = assembled_path(repo, name, rows)
            print(f'  {name} -> {path or "not in the assembled tree"}')
            if path:
                paths.append(path)
        selected = []
        if paths:
            text = subprocess.check_output([sys.executable, '-I', 'tools/harness.py', 'select', '--paths', *paths],
                                           cwd=station, text=True)
            for line in text.splitlines():
                if line in ids:
                    selected.append(line)
                else:
                    print('harness: ' + line)
        always = lists[repo]
        if '@web' in always:
            always = lists['web'] + [c for c in always if c != '@web']
        kinds = {t['id']: t['kind'] for t in manifest['targets']}
        for tid in selected:
            if kinds[tid] == 'tier':  # a whole tier runs as its parts, split over jobs
                left = {**lists['not_hosted'], **lists['not_in_whole_tier']}
                picked += [i for i in ids if kinds[i] == tid and i not in left and i not in picked]
            elif tid not in picked:
                picked.append(tid)
        picked += [c for c in expand(always, ids) if c not in picked]

    for tid, why in lists['not_hosted'].items():
        if tid in picked:
            print(f'::error title=cannot run here::{tid} is selected and {why}. '
                  f'Run it by hand: python3 -I tools/harness.py run {tid}')
        else:
            print(f'not run on hosted runners: {tid} ({why})')
    for tid, why in lists['not_in_whole_tier'].items():
        if tid not in picked:
            print(f'not part of a whole tier here: {tid} ({why})')
    print('station legs (st:*) need the stations and never run here')
    blocked = [t for t in picked if t in lists['not_hosted']]
    picked = [t for t in picked if t not in blocked]
    bad = [t for t in picked if not re.fullmatch(r'[A-Za-z0-9:._-]+', t)]
    if bad:
        fail(f'bad target names {bad!r}')
    grouping = json.loads((HERE/'jobs.json').read_text())
    if documents:
        grouping = [dict(grouping[0], cases=['*'])]
    jobs = group(picked, grouping)
    for job in jobs:
        print(f'JOB {job["name"]}: {job["cases"]}')
    output(jobs=json.dumps(jobs, separators=(',', ':')),
           head=' '.join(f'{k}={v}' for k, v in heads.items()),
           base=f'{repo}={base}', blocked=' '.join(blocked))


if __name__ == '__main__':
    main()
