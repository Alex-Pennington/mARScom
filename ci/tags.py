"""Temporary. Every sheet tag and key action the real-core specs name exists in the Web head's sheets:
the flows a controller-free pair refuses never evaluate theirs."""
import json
from pathlib import Path
import re
import sys

web = Path(sys.argv[1])
text, keys = set(), {}
for path in (web/'lang/en/new').glob('*.json'):
    text |= set(json.loads(path.read_text()).get('text', {}))
for path in (web/'sheets/new').glob('*.json'):
    for table, actions in json.loads(path.read_text()).get('keys', {}).items():
        keys.setdefault(table, set()).update(actions)
bad = []
count = 0
for spec in sorted((web/'e2e-real').glob('*.ts')):
    source = spec.read_text()
    for tag in re.findall(r"\b(?:words|wordsLike|pattern|lead)\('([^'$]+)'", source):
        count += 1
        if tag not in text:
            bad.append(f'{spec.name}: no text {tag}')
    for table, name in re.findall(r"\b(?:act|actionId|key)\('([^']+)', '([^']+)'", source):
        count += 1
        if name not in keys.get(table, ()):
            bad.append(f'{spec.name}: no key {table}.{name}')
    for screen in re.findall(r"\bscreenKey\('([^']+)'\)", source):
        count += 1
        if screen not in keys['screens']:
            bad.append(f'{spec.name}: no screen key {screen}')
print('\n'.join(bad))
print(f'{count} names checked, {len(bad)} missing')
sys.exit(bool(bad))
