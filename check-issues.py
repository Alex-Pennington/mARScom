"""Verify the Phase 12 open-issue snapshot. Optional read-only live check via gh."""
from collections import Counter
import csv
import json
from pathlib import Path
import subprocess
import sys

OWNER = 'Alex-Pennington'
BASE = f'https://github.com/{OWNER}/'
PARENTS = {'greybeard-ale-public':76,'phoenix_nest_mars':17}
CHILDREN = {'mARScom-'+k for k in 'apps audit contracts link modem network station web'.split()}


def listing(repo, state):
    result = {}
    page = 1
    while True:
        endpoint = f'repos/{OWNER}/{repo}/issues?state={state}&per_page=100&page={page}'
        items = json.loads(subprocess.check_output(['gh','api',endpoint]))
        result.update({i['html_url']:i for i in items if 'pull_request' not in i})
        if len(items)<100:
            return result
        page += 1


def verify(rows,live):
    if Counter(r['parent'] for r in rows)!=PARENTS or {r['owner'] for r in rows}!=CHILDREN:
        raise ValueError('unexpected issue coverage')
    for column,repo in [('source','parent'), ('destination','owner')]:
        if len({r[column] for r in rows})!=len(rows):
            raise ValueError('duplicate '+column)
        for row in rows:
            prefix = BASE+row[repo]+'/issues/'
            if not row[column].startswith(prefix) or not row[column][len(prefix):].isdigit():
                raise ValueError(row[column])
    print('Issue owners',dict(sorted(Counter(r['owner'] for r in rows).items())))
    with Path(__file__).with_name('inventory').joinpath('priorities.csv').open() as src:
        ranked = list(csv.DictReader(src))
    inherited = {r['destination']:r for r in rows}
    if (len(ranked)!=len(rows) or
            set(inherited)!={r['destination'] for r in ranked} or
            [r['priority'] for r in ranked]!=sorted(r['priority'] for r in ranked)):
        raise ValueError('missing, duplicate or unordered priority')
    priorities = {}
    for i,r in enumerate(ranked,1):
        if (int(r['rank'])!=i or r['priority'] not in ('P0','P1','P2','P3') or
                not r['reason'].strip() or any(r[k]!=v for k,v in inherited[r['destination']].items())):
            raise ValueError('inconsistent issue rank '+str(i))
        priorities[r['destination']] = r['priority']
    print('Priorities',dict(Counter(priorities.values())))
    if live:
        for parent in PARENTS:
            expected = {r['source'] for r in rows if r['parent']==parent}
            current = set(listing(parent,'open'))
            print(parent, 'new since snapshot',sorted(current-expected),
                  'no longer open',sorted(expected-current))
        for child in sorted(CHILDREN):
            current = listing(child,'all')
            for row in rows:
                if row['owner']==child:
                    issue = current[row['destination']]
                    actual = {label['name'] for label in issue['labels']} & {'P0','P1','P2','P3'}
                    if actual != {priorities[row['destination']]}:
                        raise ValueError('priority mismatch '+row['destination'])
                    if '('+row['source']+')' not in issue['body']:
                        raise ValueError('missing source link in '+row['destination'])
        print('All child issue links and priorities verified')


if __name__=='__main__':
    with Path(__file__).with_name('inventory').joinpath('parent-issues.csv').open() as src:
        verify(list(csv.DictReader(src)),sys.argv[1:]==['--live'])
